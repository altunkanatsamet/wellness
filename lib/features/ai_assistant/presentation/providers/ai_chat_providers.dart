import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../data/ai_chat_service.dart';
import '../../domain/chat_message.dart';
import '../../../nutrition/presentation/providers/nutrition_providers.dart';
import '../../../water/presentation/providers/water_providers.dart';
import '../../../planner/presentation/providers/task_providers.dart';
import '../../../weight/presentation/providers/weight_providers.dart';
import '../../../habits/presentation/providers/habit_providers.dart';
import '../../../profile/presentation/providers/profile_providers.dart';

final aiChatServiceProvider = Provider((ref) => AiChatService());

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
  ChatListNotifier()
      : super([
          ChatMessage(
            id: const Uuid().v4(),
            text: 'Merhaba! 👋 Bugünkü kalori, su, protein, görev, kilo veya alışkanlıklarınla ilgili soru sorabilirsin.',
            sender: ChatSender.assistant,
            dateTime: DateTime.now(),
          ),
        ]);

  Future<void> send(String text, AiChatService service, AiUserContext context, StateController<bool> typing) async {
    if (text.trim().isEmpty) return;
    state = [
      ...state,
      ChatMessage(id: const Uuid().v4(), text: text.trim(), sender: ChatSender.user, dateTime: DateTime.now()),
    ];
    typing.state = true;
    await Future.delayed(const Duration(milliseconds: 400));
    final reply = service.reply(text, context);
    typing.state = false;
    state = [
      ...state,
      ChatMessage(id: const Uuid().v4(), text: reply, sender: ChatSender.assistant, dateTime: DateTime.now()),
    ];
  }
}

final chatMessagesProvider = StateNotifierProvider<ChatListNotifier, List<ChatMessage>>((ref) => ChatListNotifier());
