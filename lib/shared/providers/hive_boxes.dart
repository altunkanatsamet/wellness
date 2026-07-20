import 'package:hive_flutter/hive_flutter.dart';

/// Tüm Hive kutuları burada tanımlanır. Kod üretimi (build_runner) gerektirmez;
/// modeller Map<String, dynamic> olarak saklanır (bkz. her feature'ın domain modeli).
class HiveBoxes {
  HiveBoxes._();

  static const String tasks = 'tasks_box';
  static const String habits = 'habits_box';
  static const String habitCompletions = 'habit_completions_box';
  static const String water = 'water_box';
  static const String meals = 'meals_box';
  static const String foodFavorites = 'food_favorites_box';
  static const String weightEntries = 'weight_entries_box';
  static const String profile = 'profile_box';
  static const String settings = 'settings_box';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox(tasks),
      Hive.openBox(habits),
      Hive.openBox(habitCompletions),
      Hive.openBox(water),
      Hive.openBox(meals),
      Hive.openBox(foodFavorites),
      Hive.openBox(weightEntries),
      Hive.openBox(profile),
      Hive.openBox(settings),
    ]);
  }
}
