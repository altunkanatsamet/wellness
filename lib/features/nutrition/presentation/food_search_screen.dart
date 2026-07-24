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
import '../../../core/widgets/animated_progress_ring.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../shared/providers/app_strings.dart';
import 'providers/nutrition_providers.dart';
import '../data/openfoodfacts_service.dart';
import '../data/turkish_core_foods.dart';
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
          : _buildSearchResults(context, query, results),
    );
  }

  Widget _buildSearchResults(BuildContext context, String query, AsyncValue<List<FoodItem>> results) {
    final localMatches = TurkishCoreFoods.search(query);

    Widget localSection() => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Önerilen', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.md),
            ...localMatches.map((f) => _FoodTile(food: f, verified: true, onTap: () => _showAddToMealSheet(context, f))),
            const SizedBox(height: AppSpacing.xxl),
          ],
        );

    return results.when(
      data: (foods) {
        if (foods.isEmpty && localMatches.isEmpty) {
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
        if (foods.isNotEmpty) ref.read(nutritionRepositoryProvider).addRecentSearch(query);
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          children: [
            if (localMatches.isNotEmpty) localSection(),
            if (foods.isNotEmpty) ...[
              if (localMatches.isNotEmpty) Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Text('Diğer Sonuçlar', style: Theme.of(context).textTheme.titleMedium),
              ),
              ...foods.map((f) => _FoodTile(food: f, onTap: () => _showAddToMealSheet(context, f))),
            ],
          ],
        );
      },
      loading: () => localMatches.isEmpty
          ? const _SearchSkeletonList()
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              children: [localSection(), const _SearchSkeletonList(shrinkWrap: true)],
            ),
      error: (e, _) {
        if (localMatches.isNotEmpty) {
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            children: [localSection()],
          );
        }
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
    );
  }

  static String _mealDative(MealType t) => switch (t) {
        MealType.breakfast => 'Kahvaltıya',
        MealType.lunch => 'Öğleye',
        MealType.dinner => 'Akşama',
        MealType.snack => 'Ara Öğüne',
      };

  static String _mealLabel(MealType t) => switch (t) {
        MealType.breakfast => 'Kahvaltı',
        MealType.lunch => 'Öğle',
        MealType.dinner => 'Akşam',
        MealType.snack => 'Ara Öğün',
      };

  void _showAddToMealSheet(BuildContext context, FoodItem food) {
    final portions = <(String, double)>[
      if (food.servingGrams != null)
        ('${food.servingSizeText ?? "1 porsiyon"} (${food.servingGrams!.round()}g)', food.servingGrams!),
      ('100 g', 100),
    ];
    var portionIndex = 0;
    final qtyController = TextEditingController(text: '1');
    MealType selected = widget.mealType ?? MealType.breakfast;

    AppBottomSheet.show(
      context,
      title: food.name,
      child: StatefulBuilder(builder: (context, setSheetState) {
        final qty = double.tryParse(qtyController.text.replaceAll(',', '.')) ?? 1;
        final grams = qty * portions[portionIndex].$2;
        final kcal = food.caloriesPer100g * grams / 100;
        final carbs = food.carbsPer100g * grams / 100;
        final protein = food.proteinPer100g * grams / 100;
        final fat = food.fatPer100g * grams / 100;
        final totalCal = carbs * 4 + protein * 4 + fat * 9;
        int pct(double macroCal) => totalCal <= 0 ? 0 : (macroCal / totalCal * 100).round();
        final goal = ref.read(nutritionRepositoryProvider).calorieGoal;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (food.brand != null || food.labels.isNotEmpty)
              Row(
                children: [
                  if (food.brand != null)
                    Flexible(child: Text(food.brand!, style: Theme.of(context).textTheme.bodySmall, overflow: TextOverflow.ellipsis)),
                  if (food.labels.isNotEmpty) ...[
                    if (food.brand != null) const SizedBox(width: AppSpacing.sm),
                    ...food.labels.map((l) => Padding(
                          padding: const EdgeInsets.only(right: AppSpacing.xs),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 3),
                            decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.12), borderRadius: AppRadius.pillR),
                            child: Text(l, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.primary)),
                          ),
                        )),
                  ],
                ],
              ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SizedBox(
                  width: 88,
                  child: AppInput(
                    label: 'Miktar',
                    controller: qtyController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setSheetState(() {}),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Porsiyon Boyutu', style: Theme.of(context).textTheme.labelMedium),
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        height: 52,
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                        decoration: BoxDecoration(
                          color: context.colors.surfaceAlt,
                          borderRadius: AppRadius.mdR,
                          border: Border.all(color: context.colors.border),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            value: portionIndex,
                            isExpanded: true,
                            borderRadius: AppRadius.mdR,
                            items: [
                              for (var i = 0; i < portions.length; i++)
                                DropdownMenuItem(value: i, child: Text(portions[i].$1, style: Theme.of(context).textTheme.bodyMedium, overflow: TextOverflow.ellipsis)),
                            ],
                            onChanged: (v) => setSheetState(() => portionIndex = v ?? 0),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            Text('Besin Bilgileri', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              color: context.colors.surfaceAlt,
              child: Center(
                child: AnimatedProgressRing(
                  progress: goal == 0 ? 0 : (kcal / goal).clamp(0, 1).toDouble(),
                  size: 116,
                  strokeWidth: 10,
                  gradientColors: const [AppColors.calorie, AppColors.calorie],
                  center: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('${kcal.round()}', style: Theme.of(context).textTheme.headlineMedium),
                      Text('kcal', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.calorie)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(child: _MacroMiniCard(label: 'Karbonhidrat', grams: carbs, pct: pct(carbs * 4), color: AppColors.macroCarb)),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: _MacroMiniCard(label: 'Protein', grams: protein, pct: pct(protein * 4), color: AppColors.macroProtein)),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: _MacroMiniCard(label: 'Yağ', grams: fat, pct: pct(fat * 9), color: AppColors.macroFat)),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Öğün', style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: MealType.values
                  .map((t) => ChoiceChip(label: Text(_mealLabel(t)), selected: selected == t, onSelected: (_) => setSheetState(() => selected = t)))
                  .toList(),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                IconButton(
                  icon: Icon(
                    ref.watch(favoritesProvider).any((f) => f.id == food.id) ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    color: AppColors.calorie,
                  ),
                  onPressed: () => ref.read(favoritesProvider.notifier).toggle(food),
                ),
                Text('Favorilere ekle', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: '${_mealDative(selected)} Ekle',
              icon: Icons.add_rounded,
              fullWidth: true,
              size: AppButtonSize.large,
              onPressed: () {
                final messenger = ScaffoldMessenger.of(context);
                var safeGrams = grams;
                var usedFallback = !grams.isFinite || grams <= 0;
                if (usedFallback) safeGrams = 100;
                try {
                  ref.read(mealListProvider.notifier).addMeal(type: selected, food: food, grams: safeGrams);
                } catch (_) {
                  // Porsiyon/gram hesaplaması ya da kayıt beklenmedik şekilde
                  // başarısız olursa sessizce 100g'a düş, kullanıcıyı uyar.
                  usedFallback = true;
                  safeGrams = 100;
                  ref.read(mealListProvider.notifier).addMeal(type: selected, food: food, grams: safeGrams);
                }
                if (usedFallback) {
                  Navigator.of(context).pop();
                  messenger.showSnackBar(
                    const SnackBar(content: Text('Porsiyon bilgisi bulunamadı, 100g olarak eklendi, gerekirse düzenle.')),
                  );
                } else {
                  Navigator.of(context).pop();
                  Navigator.of(context).pop();
                }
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
                final parsedGrams = double.tryParse(gramsController.text.replaceAll(',', '.')) ?? 100;
                final grams = (parsedGrams.isFinite && parsedGrams > 0) ? parsedGrams : 100.0;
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
  final bool verified;
  const _FoodTile({required this.food, required this.onTap, this.verified = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AppCard(
        onTap: onTap,
        child: Row(
          children: [
            const IconBadge(icon: Icons.restaurant_rounded, color: AppColors.primary, size: 44, square: true),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(child: Text(food.name, style: Theme.of(context).textTheme.bodyLarge, maxLines: 1, overflow: TextOverflow.ellipsis)),
                      if (verified) ...[
                        const SizedBox(width: AppSpacing.xs),
                        const Icon(Icons.verified_rounded, size: 15, color: AppColors.success),
                      ],
                    ],
                  ),
                  Text(
                    [
                      if (verified) 'Doğrulanmış',
                      if (food.brand != null && food.brand!.isNotEmpty) food.brand,
                      if (food.servingSizeText != null) food.servingSizeText,
                    ].whereType<String>().join(' • '),
                    style: Theme.of(context).textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${food.caloriesPer100g.round()}', style: Theme.of(context).textTheme.titleMedium),
                Text('kcal', style: Theme.of(context).textTheme.labelSmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Besin ekle akışındaki tek makro mini kartı: etiket + gram + progress bar + %.
class _MacroMiniCard extends StatelessWidget {
  final String label;
  final double grams;
  final int pct;
  final Color color;

  const _MacroMiniCard({required this.label, required this.grams, required this.pct, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: AppRadius.mdR,
        border: Border.all(color: context.colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: AppSpacing.xs),
          Text('${grams.round()}g', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: AppRadius.pillR,
            child: LinearProgressIndicator(
              value: (pct / 100).clamp(0, 1).toDouble(),
              minHeight: 5,
              backgroundColor: context.colors.surfaceAlt,
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text('%$pct', style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}

/// Arama sonuçları gelirken gösterilen, gerçek `_FoodTile` düzenini taklit
/// eden nabız (pulse) efektli iskelet liste.
class _SearchSkeletonList extends StatelessWidget {
  final bool shrinkWrap;
  const _SearchSkeletonList({this.shrinkWrap = false});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: shrinkWrap ? EdgeInsets.zero : const EdgeInsets.all(AppSpacing.xl),
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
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
