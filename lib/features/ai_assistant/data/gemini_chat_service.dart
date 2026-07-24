import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/config/app_config.dart';
import '../domain/chat_message.dart';
import 'ai_chat_service.dart';
import 'groq_direct_test.dart';

/// GEÇİCİ TEST BAYRAĞI — true iken Cloudflare Worker proxy'si DEVRE DIŞI kalır
/// ve LLM doğrudan (key gömülü [groq_direct_test.dart] üzerinden Groq API) çağrılır.
/// Yayına çıkmadan önce false yap ve Worker'ı deploy et.
const bool useDirectGeminiTest = true;

/// Günlük mesaj limiti aşıldığında fırlatılır (Worker 429 döner).
class ChatRateLimitedException implements Exception {
  const ChatRateLimitedException();
}

/// Worker'dan dönen yanıt: düz metin veya yapılandırılmış plan.
class ChatReply {
  final String text;
  final ChatPlan? plan;

  ChatReply({required this.text, this.plan});

  factory ChatReply.fromMap(Map map) {
    final type = map['type']?.toString();
    if (type == 'workout_plan' || type == 'diet_plan') {
      final plan = ChatPlan.fromMap(map);
      final label = plan.isWorkout ? 'spor programı' : 'diyet planı';
      return ChatReply(
        text: 'Senin için "${plan.title}" adında bir $label hazırladım 👇',
        plan: plan.days.isEmpty ? null : plan,
      );
    }
    return ChatReply(text: map['text']?.toString() ?? '');
  }
}

/// Gemini destekli sohbet servisi. Gemini'yi DOĞRUDAN çağırmaz; API key'in
/// yalnızca secret olarak durduğu Cloudflare Worker proxy'sini çağırır
/// (bkz. cloudflare_proxy/). Hata durumunda çağıran taraf kural tabanlı
/// [AiChatService]'e düşer.
class GeminiChatService {
  static const Duration _timeout = Duration(seconds: 25);

  Future<ChatReply> send({
    required String message,
    required String deviceId,
    required List<ChatMessage> history,
    required AiUserContext ctx,
    String? userName,
  }) async {
    // GEÇİCİ: bayrak açıkken Worker'ı atla, LLM'i (Groq) doğrudan çağır.
    if (useDirectGeminiTest) {
      final map = await fetchGroqDirect(
        message: message,
        history: history
            .where((m) => m.text.isNotEmpty)
            .toList()
            .reversed
            .take(10)
            .toList()
            .reversed
            .map((m) => {
                  'role': m.sender == ChatSender.assistant ? 'assistant' : 'user',
                  'text': m.text,
                })
            .toList(),
        ctx: ctx,
        userName: userName,
        timeout: _timeout,
      );
      return ChatReply.fromMap(map);
    }

    if (!AppConfig.chatProxyConfigured) {
      throw StateError('chat proxy yapılandırılmadı');
    }

    final res = await http
        .post(
          Uri.parse('${AppConfig.chatProxyUrl}/chat'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'deviceId': deviceId,
            'message': message,
            'history': history
                .where((m) => m.text.isNotEmpty)
                .toList()
                .reversed
                .take(10)
                .toList()
                .reversed
                .map((m) => {
                      'role': m.sender == ChatSender.assistant ? 'assistant' : 'user',
                      'text': m.text,
                    })
                .toList(),
            'userContext': {
              'name': userName,
              'caloriesEaten': ctx.caloriesEaten,
              'calorieGoal': ctx.calorieGoal,
              'proteinEaten': ctx.proteinEaten,
              'proteinGoal': ctx.proteinGoal,
              'waterMl': ctx.waterMl,
              'waterGoalMl': ctx.waterGoalMl,
              'tasksTotal': ctx.tasksTotal,
              'tasksDone': ctx.tasksDone,
              'latestWeightKg': ctx.latestWeightKg,
              'bmi': ctx.bmi,
              'activeHabitsCount': ctx.activeHabitsCount,
              'longestHabitStreak': ctx.longestHabitStreak,
            },
          }),
        )
        .timeout(_timeout);

    if (res.statusCode == 429) throw const ChatRateLimitedException();
    if (res.statusCode != 200) {
      throw http.ClientException('proxy ${res.statusCode}');
    }

    final body = jsonDecode(utf8.decode(res.bodyBytes));
    if (body is! Map) throw const FormatException('beklenmeyen yanıt');
    return ChatReply.fromMap(body);
  }
}
