import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../data/nutrition_repository.dart';
import '../../data/openfoodfacts_service.dart';
import '../../domain/food_model.dart';

final nutritionRepositoryProvider = Provider((ref) => NutritionRepository());
final openFoodFactsServiceProvider = Provider((ref) => OpenFoodFactsService());

class MealListNotifier extends StateNotifier<List<MealEntry>> {
  final NutritionRepository repo;
  MealListNotifier(this.repo) : super(repo.getAllMeals());

  void refresh() => state = repo.getAllMeals();

  Future<void> addMeal({required MealType type, required FoodItem food, required double grams}) async {
    await repo.addMeal(MealEntry(id: const Uuid().v4(), dateTime: DateTime.now(), type: type, food: food, grams: grams));
    refresh();
  }

  Future<void> remove(String id) async {
    await repo.removeMeal(id);
    refresh();
  }
}

final mealListProvider = StateNotifierProvider<MealListNotifier, List<MealEntry>>((ref) => MealListNotifier(ref.watch(nutritionRepositoryProvider)));

final todayMealsProvider = Provider((ref) {
  ref.watch(mealListProvider);
  return ref.read(nutritionRepositoryProvider).getMealsForDay(DateTime.now());
});

class DailyNutritionTotals {
  final double calories, protein, carbs, fat, fiber;
  DailyNutritionTotals({this.calories = 0, this.protein = 0, this.carbs = 0, this.fat = 0, this.fiber = 0});
}

final todayTotalsProvider = Provider((ref) {
  final meals = ref.watch(todayMealsProvider);
  return meals.fold<DailyNutritionTotals>(
    DailyNutritionTotals(),
    (acc, m) => DailyNutritionTotals(
      calories: acc.calories + m.calories,
      protein: acc.protein + m.protein,
      carbs: acc.carbs + m.carbs,
      fat: acc.fat + m.fat,
      fiber: acc.fiber + m.fiber,
    ),
  );
});

// Arama state'i (async)
final foodSearchQueryProvider = StateProvider<String>((ref) => '');

const _searchDebounce = Duration(milliseconds: 400);

final foodSearchResultsProvider = FutureProvider<List<FoodItem>>((ref) async {
  final query = ref.watch(foodSearchQueryProvider);
  if (query.trim().length < 2) return [];

  // Kullanıcı yazmayı bitirdikten kısa bir süre sonra arama atar; her tuş
  // vuruşunda yeni bir istek gitmesini engeller. Sorgu tekrar değişirse bu
  // provider yeniden kurulur, `cancelled` true olur ve arama atılmadan çıkılır.
  var cancelled = false;
  ref.onDispose(() => cancelled = true);
  await Future.delayed(_searchDebounce);
  if (cancelled) return [];

  final service = ref.watch(openFoodFactsServiceProvider);
  return service.search(query);
});

class FavoritesNotifier extends StateNotifier<List<FoodItem>> {
  final NutritionRepository repo;
  FavoritesNotifier(this.repo) : super(repo.getFavorites());

  void refresh() => state = repo.getFavorites();

  Future<void> toggle(FoodItem food) async {
    if (repo.isFavorite(food.id)) {
      await repo.removeFavorite(food.id);
    } else {
      await repo.addFavorite(food);
    }
    refresh();
  }
}

final favoritesProvider = StateNotifierProvider<FavoritesNotifier, List<FoodItem>>((ref) => FavoritesNotifier(ref.watch(nutritionRepositoryProvider)));
