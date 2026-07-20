import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/profile_repository.dart';
import '../../../planner/presentation/providers/task_providers.dart';
import '../../../water/presentation/providers/water_providers.dart';
import '../../../weight/presentation/providers/weight_providers.dart';
import '../../../habits/presentation/providers/habit_providers.dart';

final profileRepositoryProvider = Provider((ref) => ProfileRepository());

class ProfileNameNotifier extends StateNotifier<String> {
  final ProfileRepository repo;
  ProfileNameNotifier(this.repo) : super(repo.name);

  Future<void> set(String name) async {
    await repo.setName(name);
    state = name;
  }
}

final profileNameProvider = StateNotifierProvider<ProfileNameNotifier, String>((ref) => ProfileNameNotifier(ref.watch(profileRepositoryProvider)));

class ProfileStats {
  final int totalTasksDone;
  final int totalWaterLiters;
  final double totalWeightLossKg;
  final int longestHabitStreak;
  final int badgeCount;

  ProfileStats({
    required this.totalTasksDone,
    required this.totalWaterLiters,
    required this.totalWeightLossKg,
    required this.longestHabitStreak,
    required this.badgeCount,
  });
}

final profileStatsProvider = Provider((ref) {
  final tasks = ref.watch(taskListProvider);
  final water = ref.watch(waterProvider);
  final weights = ref.watch(weightListProvider);
  final habits = ref.watch(habitListProvider);
  final habitRepo = ref.watch(habitRepositoryProvider);

  final doneTasks = tasks.where((t) => t.done).length;
  final totalWaterMl = water.fold(0, (sum, w) => sum + w.amountMl);
  final weightLoss = weights.length >= 2 ? (weights.first.weightKg - weights.last.weightKg) : 0.0;
  final longestStreak = habits.isEmpty ? 0 : habits.map((h) => habitRepo.currentStreak(h.id)).reduce((a, b) => a > b ? a : b);

  var badges = 0;
  if (doneTasks >= 10) badges++;
  if (doneTasks >= 100) badges++;
  if (totalWaterMl >= 50000) badges++;
  if (longestStreak >= 7) badges++;
  if (longestStreak >= 30) badges++;
  if (weightLoss > 1) badges++;

  return ProfileStats(
    totalTasksDone: doneTasks,
    totalWaterLiters: (totalWaterMl / 1000).round(),
    totalWeightLossKg: weightLoss,
    longestHabitStreak: longestStreak,
    badgeCount: badges,
  );
});
