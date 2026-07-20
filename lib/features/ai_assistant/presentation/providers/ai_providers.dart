import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/ai_suggestion_service.dart';
import '../../domain/ai_suggestion.dart';
import '../../../nutrition/presentation/providers/nutrition_providers.dart';
import '../../../water/presentation/providers/water_providers.dart';
import '../../../planner/presentation/providers/task_providers.dart';
import '../../../profile/presentation/providers/profile_providers.dart';

final aiSuggestionServiceProvider = Provider((ref) => AiSuggestionService());

final aiSuggestionsProvider = Provider<List<AiSuggestion>>((ref) {
  final totals = ref.watch(todayTotalsProvider);
  final repo = ref.watch(nutritionRepositoryProvider);
  final waterMl = ref.watch(waterTodayTotalProvider);
  final waterGoal = ref.watch(waterGoalProvider);
  final todayTasks = ref.watch(todayTasksProvider);
  final stats = ref.watch(profileStatsProvider);

  return ref.watch(aiSuggestionServiceProvider).generate(
        caloriesEaten: totals.calories,
        calorieGoal: repo.calorieGoal,
        proteinEaten: totals.protein,
        proteinGoal: repo.proteinGoal,
        carbsEaten: totals.carbs,
        carbGoal: repo.carbGoal,
        fatEaten: totals.fat,
        fatGoal: repo.fatGoal,
        waterMl: waterMl,
        waterGoalMl: waterGoal,
        tasksTotal: todayTasks.length,
        tasksDone: todayTasks.where((t) => t.done).length,
        longestHabitStreak: stats.longestHabitStreak,
      );
});
