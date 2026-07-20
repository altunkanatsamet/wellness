import 'package:hive_flutter/hive_flutter.dart';
import '../../../shared/providers/hive_boxes.dart';
import '../../../core/utils/date_utils.dart';
import '../domain/habit_model.dart';

class HabitRepository {
  Box get _habitsBox => Hive.box(HiveBoxes.habits);
  Box get _completionsBox => Hive.box(HiveBoxes.habitCompletions);

  List<HabitModel> getAll() => _habitsBox.values.map((e) => HabitModel.fromMap(e as Map)).toList();

  Future<void> add(HabitModel habit) => _habitsBox.put(habit.id, habit.toMap());

  Future<void> delete(String id) async {
    await _habitsBox.delete(id);
    final toRemove = _completionsBox.values
        .map((e) => HabitCompletion.fromMap(e as Map))
        .where((c) => c.habitId == id)
        .map((c) => c.id)
        .toList();
    for (final key in toRemove) {
      await _completionsBox.delete(key);
    }
  }

  List<HabitCompletion> completionsFor(String habitId) => _completionsBox.values
      .map((e) => HabitCompletion.fromMap(e as Map))
      .where((c) => c.habitId == habitId)
      .toList();

  bool isDoneOn(String habitId, DateTime day) =>
      completionsFor(habitId).any((c) => AppDateUtils.isSameDay(c.date, day));

  Future<void> toggleDay(String habitId, DateTime day) async {
    final existing = completionsFor(habitId).where((c) => AppDateUtils.isSameDay(c.date, day)).toList();
    if (existing.isNotEmpty) {
      await _completionsBox.delete(existing.first.id);
    } else {
      final entry = HabitCompletion(id: '$habitId-${AppDateUtils.dayKey(day)}', habitId: habitId, date: day);
      await _completionsBox.put(entry.id, entry.toMap());
    }
  }

  /// Bugünden geriye giderek kesintisiz gün sayısı.
  int currentStreak(String habitId) {
    var streak = 0;
    var cursor = DateTime.now();
    while (isDoneOn(habitId, cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  double completionRateLast30Days(String habitId) {
    final days = AppDateUtils.lastNDays(30);
    final done = days.where((d) => isDoneOn(habitId, d)).length;
    return done / days.length;
  }
}
