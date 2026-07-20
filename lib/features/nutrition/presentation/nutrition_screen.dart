import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../shared/providers/app_strings.dart';
import 'providers/nutrition_providers.dart';
import '../domain/food_model.dart';
import 'food_search_screen.dart';
import 'widgets/macro_bar.dart';

class NutritionScreen extends ConsumerWidget {
  const NutritionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final totals = ref.watch(todayTotalsProvider);
    final repo = ref.watch(nutritionRepositoryProvider);
    final meals = ref.watch(todayMealsProvider);

    final byType = <MealType, List<MealEntry>>{for (final t in MealType.values) t: []};
    for (final m in meals) {
      byType[m.type]!.add(m);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(s.nutrition),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FoodSearchScreen())),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.huge),
        children: [
          AppCard(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.calories, style: Theme.of(context).textTheme.labelMedium),
                        Text('${totals.calories.round()}', style: Theme.of(context).textTheme.displaySmall),
                        Text('${s.goal}: ${repo.calorieGoal.round()} kcal', style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                    SizedBox(
                      width: 90,
                      height: 90,
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 3,
                          centerSpaceRadius: 26,
                          sections: [
                            PieChartSectionData(value: totals.protein * 4, color: AppColors.macroProtein, showTitle: false, radius: 16),
                            PieChartSectionData(value: totals.carbs * 4, color: AppColors.macroCarb, showTitle: false, radius: 16),
                            PieChartSectionData(value: totals.fat * 9, color: AppColors.macroFat, showTitle: false, radius: 16),
                            if (totals.calories == 0) PieChartSectionData(value: 1, color: AppColors.lightBorder, showTitle: false, radius: 16),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                MacroBar(label: s.protein, value: totals.protein, goal: repo.proteinGoal, color: AppColors.macroProtein),
                const SizedBox(height: AppSpacing.md),
                MacroBar(label: s.carbs, value: totals.carbs, goal: repo.carbGoal, color: AppColors.macroCarb),
                const SizedBox(height: AppSpacing.md),
                MacroBar(label: s.fat, value: totals.fat, goal: repo.fatGoal, color: AppColors.macroFat),
                const SizedBox(height: AppSpacing.md),
                MacroBar(label: s.fiber, value: totals.fiber, goal: 30, color: AppColors.macroFiber),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxxl),
          for (final type in MealType.values) ...[
            _MealSection(type: type, entries: byType[type]!),
            const SizedBox(height: AppSpacing.xl),
          ],
        ],
      ),
    );
  }
}

class _MealSection extends ConsumerWidget {
  final MealType type;
  final List<MealEntry> entries;
  const _MealSection({required this.type, required this.entries});

  String _label(AppStrings s) => switch (type) {
        MealType.breakfast => s.breakfast,
        MealType.lunch => s.lunch,
        MealType.dinner => s.dinner,
        MealType.snack => s.snack,
      };

  IconData get _icon => switch (type) {
        MealType.breakfast => Icons.free_breakfast_rounded,
        MealType.lunch => Icons.lunch_dining_rounded,
        MealType.dinner => Icons.dinner_dining_rounded,
        MealType.snack => Icons.cookie_rounded,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final totalCal = entries.fold(0.0, (sum, e) => sum + e.calories);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [Icon(_icon, size: 18, color: AppColors.tertiary), const SizedBox(width: AppSpacing.sm), Text(_label(s), style: Theme.of(context).textTheme.titleMedium)]),
              Row(
                children: [
                  Text('${totalCal.round()} kcal', style: Theme.of(context).textTheme.bodySmall),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline_rounded, size: 20),
                    onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => FoodSearchScreen(mealType: type))),
                  ),
                ],
              ),
            ],
          ),
          if (entries.isNotEmpty) const Divider(height: AppSpacing.lg),
          ...entries.map((e) => Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Row(
                  children: [
                    Expanded(child: Text('${e.food.name} · ${e.grams.round()}g', style: Theme.of(context).textTheme.bodyMedium)),
                    Text('${e.calories.round()} kcal', style: Theme.of(context).textTheme.bodySmall),
                    IconButton(
                      icon: Icon(Icons.close_rounded, size: 18, color: context.colors.textTertiary),
                      onPressed: () => ref.read(mealListProvider.notifier).remove(e.id),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}
