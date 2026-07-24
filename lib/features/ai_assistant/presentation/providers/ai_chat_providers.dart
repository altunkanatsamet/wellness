import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../data/ai_chat_service.dart';
import '../../data/gemini_chat_service.dart';
import '../../domain/chat_message.dart';
import '../../../../shared/providers/hive_boxes.dart';
import '../../../nutrition/presentation/providers/nutrition_providers.dart';
import '../../../water/presentation/providers/water_providers.dart';
import '../../../planner/presentation/providers/task_providers.dart';
import '../../../weight/presentation/providers/weight_providers.dart';
import '../../../habits/presentation/providers/habit_providers.dart';
import '../../../profile/presentation/providers/profile_providers.dart';

final aiChatServiceProvider = Provider((ref) => AiChatService());
final geminiChatServiceProvider = Provider((ref) => GeminiChatService());

/// Rate limit için anonim, cihazda üretilip Hive'da saklanan kimlik.
final deviceIdProvider = Provider<String>((ref) {
  final box = Hive.box(HiveBoxes.settings);
  var id = box.get('deviceId') as String?;
  if (id == null) {
    id = const Uuid().v4();
    box.put('deviceId', id);
  }
  return id;
});

final aiUserContextProvider = Provider<AiUserContext>((ref) {
  final totals = ref.watch(todayTotalsProvider);
  final repo = ref.watch(nutritionRepositoryProvider);
  final waterMl = ref.watch(waterTodayTotalProvider);
  final waterGoal = ref.watch(waterGoalProvider);
  final todayTasks = ref.watch(todayTasksProvider);
  final latestWeight = ref.watch(latestWeightProvider);
  final heightCm = ref.watch(profileRepositoryProvider).heightCm;
  final habits = ref.watch(habitListProvider);
  final stats = ref.watch(profileStatsProvider);

  final bmi = latestWeight != null && heightCm > 0 ? latestWeight.weightKg / ((heightCm / 100) * (heightCm / 100)) : null;

  return AiUserContext(
    caloriesEaten: totals.calories,
    calorieGoal: repo.calorieGoal,
    proteinEaten: totals.protein,
    proteinGoal: repo.proteinGoal,
    waterMl: waterMl,
    waterGoalMl: waterGoal,
    tasksTotal: todayTasks.length,
    tasksDone: todayTasks.where((t) => t.done).length,
    latestWeightKg: latestWeight?.weightKg,
    bmi: bmi,
    activeHabitsCount: habits.length,
    longestHabitStreak: stats.longestHabitStreak,
  );
});

final chatTypingProvider = StateProvider<bool>((ref) => false);

class ChatListNotifier extends StateNotifier<List<ChatMessage>> {
  final Ref ref;

  ChatListNotifier(this.ref)
      : super([
          ChatMessage(
            id: const Uuid().v4(),
            text: 'Merhaba! Ben Vitalis koçun 💪 Sana özel spor programı hazırlayabilir, '
                'diyet planı oluşturabilir ya da güncel verilerine göre soru-cevap yapabiliriz. '
                'Ne yapmak istersin?',
            sender: ChatSender.assistant,
            dateTime: DateTime.now(),
          ),
        ]);

  Future<void> send(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    state = [
      ...state,
      ChatMessage(id: const Uuid().v4(), text: trimmed, sender: ChatSender.user, dateTime: DateTime.now()),
    ];
    ref.read(chatTypingProvider.notifier).state = true;

    String replyText;
    ChatPlan? plan;
    try {
      final reply = await ref.read(geminiChatServiceProvider).send(
            message: trimmed,
            deviceId: ref.read(deviceIdProvider),
            history: state,
            ctx: ref.read(aiUserContextProvider),
            userName: ref.read(profileNameProvider),
          );
      replyText = reply.text;
      plan = reply.plan;
    } on ChatRateLimitedException {
      replyText = 'Bugünlük mesaj hakkın doldu 😌 Yarın kaldığımız yerden devam edelim.';
    } catch (_) {
      // İnternet yok / Worker hata verdi / proxy henüz kurulmadı → kural tabanlı motor
      replyText = ref.read(aiChatServiceProvider).reply(trimmed, ref.read(aiUserContextProvider));
    }

    if (!mounted) return;
    ref.read(chatTypingProvider.notifier).state = false;
    state = [
      ...state,
      ChatMessage(id: const Uuid().v4(), text: replyText, sender: ChatSender.assistant, dateTime: DateTime.now(), plan: plan),
    ];
  }
}

final chatMessagesProvider = StateNotifierProvider<ChatListNotifier, List<ChatMessage>>((ref) => ChatListNotifier(ref));
