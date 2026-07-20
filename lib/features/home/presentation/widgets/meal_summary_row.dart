import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../nutrition/domain/food_model.dart';
import '../../../nutrition/presentation/providers/nutrition_providers.dart';

/// Bugünün öğünlerini (kahvaltı/öğle/akşam/ara öğün) toplam kalorileriyle
/// tek satırda özetler. [onDark] true olduğunda koyu hero kart zemini için
/// açık renk metin/ikon kullanır.
class MealSummaryRow extends ConsumerWidget {
  final bool onDark;

  const MealSummaryRow({super.key, this.onDark = false});

  String _label(MealType t) => switch (t) {
        MealType.breakfast => 'Kahvaltı',
        MealType.lunch => 'Öğle',
        MealType.dinner => 'Akşam',
        MealType.snack => 'Ara Öğün',
      };

  IconData _icon(MealType t) => switch (t) {
        MealType.breakfast => Icons.free_breakfast_rounded,
        MealType.lunch => Icons.lunch_dining_rounded,
        MealType.dinner => Icons.dinner_dining_rounded,
        MealType.snack => Icons.cookie_rounded,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final meals = ref.watch(todayMealsProvider);
    final byType = <MealType, double>{for (final t in MealType.values) t: 0};
    for (final m in meals) {
      byType[m.type] = byType[m.type]! + m.calories;
    }

    final badgeColor = onDark ? Colors.white.withValues(alpha: 0.14) : context.colors.iconBg;
    final iconColor = onDark ? Colors.white : AppColors.secondary;
    final valueStyle = Theme.of(context).textTheme.titleSmall?.copyWith(color: onDark ? Colors.white : null);
    final labelStyle = Theme.of(context).textTheme.bodySmall?.copyWith(color: onDark ? Colors.white70 : null);

    return Row(
      children: MealType.values.map((t) {
        return Expanded(
          child: Column(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(color: badgeColor, shape: BoxShape.circle),
                child: Icon(_icon(t), size: 16, color: iconColor),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text('${byType[t]!.round()}', style: valueStyle),
              Text(_label(t), style: labelStyle, maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        );
      }).toList(),
    );
  }
}
