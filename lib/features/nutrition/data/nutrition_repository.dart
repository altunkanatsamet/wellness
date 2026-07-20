import 'package:hive_flutter/hive_flutter.dart';
import '../../../shared/providers/hive_boxes.dart';
import '../../../core/utils/date_utils.dart';
import '../domain/food_model.dart';

class NutritionRepository {
  Box get _mealsBox => Hive.box(HiveBoxes.meals);
  Box get _favoritesBox => Hive.box(HiveBoxes.foodFavorites);
  Box get _settingsBox => Hive.box(HiveBoxes.settings);

  List<MealEntry> getAllMeals() => _mealsBox.values.map((e) => MealEntry.fromMap(e as Map)).toList();

  List<MealEntry> getMealsForDay(DateTime day) =>
      getAllMeals().where((m) => AppDateUtils.isSameDay(m.dateTime, day)).toList()
        ..sort((a, b) => a.dateTime.compareTo(b.dateTime));

  Future<void> addMeal(MealEntry meal) => _mealsBox.put(meal.id, meal.toMap());
  Future<void> removeMeal(String id) => _mealsBox.delete(id);

  // Favoriler
  List<FoodItem> getFavorites() => _favoritesBox.values.map((e) => FoodItem.fromMap(e as Map)).toList();
  Future<void> addFavorite(FoodItem food) => _favoritesBox.put(food.id, food.toMap());
  Future<void> removeFavorite(String id) => _favoritesBox.delete(id);
  bool isFavorite(String id) => _favoritesBox.containsKey(id);

  // Son aramalar (isim listesi, en fazla 10)
  List<String> getRecentSearches() => (_settingsBox.get('recentFoodSearches', defaultValue: <String>[]) as List).cast<String>();

  Future<void> addRecentSearch(String term) async {
    final list = getRecentSearches().where((e) => e.toLowerCase() != term.toLowerCase()).toList();
    list.insert(0, term);
    await _settingsBox.put('recentFoodSearches', list.take(10).toList());
  }

  // Günlük hedefler
  double get calorieGoal => (_settingsBox.get('calorieGoal', defaultValue: 2200) as num).toDouble();
  double get proteinGoal => (_settingsBox.get('proteinGoal', defaultValue: 120) as num).toDouble();
  double get carbGoal => (_settingsBox.get('carbGoal', defaultValue: 250) as num).toDouble();
  double get fatGoal => (_settingsBox.get('fatGoal', defaultValue: 70) as num).toDouble();

  Future<void> setGoals({double? calorie, double? protein, double? carb, double? fat}) async {
    if (calorie != null) await _settingsBox.put('calorieGoal', calorie);
    if (protein != null) await _settingsBox.put('proteinGoal', protein);
    if (carb != null) await _settingsBox.put('carbGoal', carb);
    if (fat != null) await _settingsBox.put('fatGoal', fat);
  }
}
