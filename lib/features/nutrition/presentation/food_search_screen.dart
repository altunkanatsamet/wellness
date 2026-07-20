import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_input.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../shared/providers/app_strings.dart';
import 'providers/nutrition_providers.dart';
import '../data/openfoodfacts_service.dart';
import '../domain/food_model.dart';

class FoodSearchScreen extends ConsumerStatefulWidget {
  final MealType? mealType;
  const FoodSearchScreen({super.key, this.mealType});

  @override
  ConsumerState<FoodSearchScreen> createState() => _FoodSearchScreenState();
}

class _FoodSearchScreenState extends ConsumerState<FoodSearchScreen> {
  final _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final query = ref.watch(foodSearchQueryProvider);
    final results = ref.watch(foodSearchResultsProvider);
    final favorites = ref.watch(favoritesProvider);
    final repo = ref.watch(nutritionRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: AppInput(
          hint: 'Besin ara (ör. yulaf, tavuk göğsü)',
          controller: _controller,
          prefixIcon: Icons.search_rounded,
          onChanged: (v) => ref.read(foodSearchQueryProvider.notifier).state = v,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded),
            onPressed: () => _showManualAddSheet(context),
            tooltip: 'Manuel ekle',
          ),
        ],
      ),
      body: query.trim().length < 2
          ? ListView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              children: [
                if (favorites.isNotEmpty) ...[
                  Text(s.favorites, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.md),
                  ...favorites.map((f) => _FoodTile(food: f, onTap: () => _showAddToMealSheet(context, f))),
                  const SizedBox(height: AppSpacing.xxl),
                ],
                if (repo.getRecentSearches().isNotEmpty) ...[
                  Text(s.recent, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    children: repo.getRecentSearches().map((term) {
                      return ActionChip(
                        label: Text(term),
                        onPressed: () {
                          _controller.text = term;
                          ref.read(foodSearchQueryProvider.notifier).state = term;
                        },
                      );
                    }).toList(),
                  ),
                ],
              ],
            )
          : results.when(
              data: (foods) {
                if (foods.isEmpty) {
                  return Center(
                    child: EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'Sonuç bulunamadı',
                      message: '"$query" için bir eşleşme yok.',
                      actionLabel: 'Manuel olarak ekle',
                      onAction: () => _showManualAddSheet(context, initialName: query),
                    ),
                  );
                }
                ref.read(nutritionRepositoryProvider).addRecentSearch(query);
                return ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  itemCount: foods.length,
                  itemBuilder: (context, i) => _FoodTile(food: foods[i], onTap: () => _showAddToMealSheet(context, foods[i])),
                );
              },
              loading: () => const _SearchSkeletonList(),
              error: (e, _) {
                final isConnectionError = e is OpenFoodFactsConnectionException;
                return Center(
                  child: EmptyState(
                    icon: isConnectionError ? Icons.wifi_off_rounded : Icons.error_outline_rounded,
                    title: isConnectionError ? 'İnternet bağlantını kontrol et' : 'Arama başarısız oldu',
                    message: isConnectionError ? 'Ağa bağlanılamadı, tekrar denemek ister misin?' : 'Beklenmeyen bir hata oluştu.',
                    actionLabel: 'Tekrar Dene',
                    onAction: () => ref.invalidate(foodSearchResultsProvider),
                  ),
                );
              },
            ),
    );
  }

  void _showAddToMealSheet(BuildContext context, FoodItem food) {
    final gramsController = TextEditingController(text: '100');
    MealType selected = widget.mealType ?? MealType.breakfast;
    AppBottomSheet.show(
      context,
      title: food.name,
      child: StatefulBuilder(builder: (context, setSheetState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (food.brand != null) Text(food.brand!, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: AppSpacing.md),
            AppInput(label: 'Gram', controller: gramsController, keyboardType: TextInputType.number),
            const SizedBox(height: AppSpacing.lg),
            Text('Öğün', style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: MealType.values.map((t) {
                final label = switch (t) {
                  MealType.breakfast => 'Kahvaltı',
                  MealType.lunch => 'Öğle',
                  MealType.dinner => 'Akşam',
                  MealType.snack => 'Ara Öğün',
                };
                return ChoiceChip(label: Text(label), selected: selected == t, onSelected: (_) => setSheetState(() => selected = t));
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                IconButton(
                  icon: Icon(
                    ref.watch(favoritesProvider).any((f) => f.id == food.id) ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    color: AppColors.tertiary,
                  ),
                  onPressed: () => ref.read(favoritesProvider.notifier).toggle(food),
                ),
                Text('Favorilere ekle', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'Öğüne Ekle',
              fullWidth: true,
              size: AppButtonSize.large,
              onPressed: () {
                final grams = double.tryParse(gramsController.text.replaceAll(',', '.')) ?? 100;
                ref.read(mealListProvider.notifier).addMeal(type: selected, food: food, grams: grams);
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      }),
    );
  }

  void _showManualAddSheet(BuildContext context, {String initialName = ''}) {
    final nameController = TextEditingController(text: initialName);
    final calController = TextEditingController();
    final proteinController = TextEditingController();
    final carbController = TextEditingController();
    final fatController = TextEditingController();
    final gramsController = TextEditingController(text: '100');
    MealType selected = widget.mealType ?? MealType.breakfast;

    AppBottomSheet.show(
      context,
      title: 'Manuel Besin Ekle',
      child: StatefulBuilder(builder: (context, setSheetState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppInput(label: 'İsim', controller: nameController),
            const SizedBox(height: AppSpacing.md),
            Row(children: [
              Expanded(child: AppInput(label: 'Kalori (100g)', controller: calController, keyboardType: TextInputType.number)),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: AppInput(label: 'Gram', controller: gramsController, keyboardType: TextInputType.number)),
            ]),
            const SizedBox(height: AppSpacing.md),
            Row(children: [
              Expanded(child: AppInput(label: 'Protein (g)', controller: proteinController, keyboardType: TextInputType.number)),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: AppInput(label: 'Karb. (g)', controller: carbController, keyboardType: TextInputType.number)),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: AppInput(label: 'Yağ (g)', controller: fatController, keyboardType: TextInputType.number)),
            ]),
            const SizedBox(height: AppSpacing.lg),
            Text('Öğün', style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: MealType.values.map((t) {
                final label = switch (t) {
                  MealType.breakfast => 'Kahvaltı',
                  MealType.lunch => 'Öğle',
                  MealType.dinner => 'Akşam',
                  MealType.snack => 'Ara Öğün',
                };
                return ChoiceChip(label: Text(label), selected: selected == t, onSelected: (_) => setSheetState(() => selected = t));
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.xxl),
            AppButton(
              label: 'Ekle',
              fullWidth: true,
              size: AppButtonSize.large,
              onPressed: () {
                if (nameController.text.trim().isEmpty) return;
                final food = FoodItem(
                  id: const Uuid().v4(),
                  name: nameController.text.trim(),
                  caloriesPer100g: double.tryParse(calController.text.replaceAll(',', '.')) ?? 0,
                  proteinPer100g: double.tryParse(proteinController.text.replaceAll(',', '.')) ?? 0,
                  carbsPer100g: double.tryParse(carbController.text.replaceAll(',', '.')) ?? 0,
                  fatPer100g: double.tryParse(fatController.text.replaceAll(',', '.')) ?? 0,
                  source: 'manual',
                );
                final grams = double.tryParse(gramsController.text.replaceAll(',', '.')) ?? 100;
                ref.read(mealListProvider.notifier).addMeal(type: selected, food: food, grams: grams);
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      }),
    );
  }
}

class _FoodTile extends StatelessWidget {
  final FoodItem food;
  final VoidCallback onTap;
  const _FoodTile({required this.food, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AppCard(
        onTap: onTap,
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: context.colors.iconBg, borderRadius: AppRadius.mdR),
              child: const Icon(Icons.restaurant_rounded, color: AppColors.secondary, size: 20),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(food.name, style: Theme.of(context).textTheme.bodyLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
                  if (food.brand != null) Text(food.brand!, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            Text('${food.caloriesPer100g.round()} kcal/100g', style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

/// Arama sonuçları gelirken gösterilen, gerçek `_FoodTile` düzenini taklit
/// eden nabız (pulse) efektli iskelet liste.
class _SearchSkeletonList extends StatelessWidget {
  const _SearchSkeletonList();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.xl),
      itemCount: 4,
      itemBuilder: (context, i) => const _SkeletonFoodTile(),
    );
  }
}

class _SkeletonFoodTile extends StatefulWidget {
  const _SkeletonFoodTile();

  @override
  State<_SkeletonFoodTile> createState() => _SkeletonFoodTileState();
}

class _SkeletonFoodTileState extends State<_SkeletonFoodTile> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = context.colors.surfaceAlt;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) => Opacity(opacity: 0.4 + _controller.value * 0.4, child: child),
        child: AppCard(
          child: Row(
            children: [
              Container(width: 44, height: 44, decoration: BoxDecoration(color: baseColor, borderRadius: AppRadius.mdR)),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(height: 14, width: double.infinity, decoration: BoxDecoration(color: baseColor, borderRadius: AppRadius.smR)),
                    const SizedBox(height: AppSpacing.xs),
                    Container(height: 12, width: 80, decoration: BoxDecoration(color: baseColor, borderRadius: AppRadius.smR)),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Container(height: 12, width: 60, decoration: BoxDecoration(color: baseColor, borderRadius: AppRadius.smR)),
            ],
          ),
        ),
      ),
    );
  }
}
