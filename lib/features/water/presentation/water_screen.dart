import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/animated_progress_ring.dart';
import '../../../core/widgets/app_bar_chart.dart';
import '../../../core/utils/date_utils.dart';
import '../../../shared/providers/app_strings.dart';
import 'providers/water_providers.dart';

class WaterScreen extends ConsumerWidget {
  const WaterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final total = ref.watch(waterTodayTotalProvider);
    final goal = ref.watch(waterGoalProvider);
    final ratio = goal == 0 ? 0.0 : (total / goal).clamp(0, 1.3);
    final repo = ref.watch(waterRepositoryProvider);
    final days = AppDateUtils.lastNDays(7);
    final weekValues = days.map((d) => repo.totalForDay(d).toDouble()).toList();
    final weekAvg = weekValues.reduce((a, b) => a + b) / weekValues.length;

    return Scaffold(
      appBar: AppBar(title: Text(s.water)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.huge),
        children: [
          Center(
            child: AnimatedProgressRing(
              progress: ratio.toDouble(),
              size: 220,
              strokeWidth: 18,
              gradientColors: AppColors.waterGradient,
              center: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.water_drop_rounded, color: AppColors.secondary, size: 32),
                  const SizedBox(height: AppSpacing.sm),
                  Text('$total ml', style: Theme.of(context).textTheme.displaySmall),
                  Text('${s.goal}: $goal ml', style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xxxl),
          Row(
            children: [200, 250, 330, 500].map((ml) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                  child: AppCard(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                    onTap: () => ref.read(waterProvider.notifier).addAmount(ml),
                    child: Column(
                      children: [
                        const Icon(Icons.local_drink_rounded, color: AppColors.secondary),
                        const SizedBox(height: AppSpacing.xs),
                        Text('${ml}ml', style: Theme.of(context).textTheme.labelMedium),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.xxxl),
          Text(s.weeklyProgress, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: AppBarChart(
              labels: [for (final d in days) AppDateUtils.weekdaysTr[d.weekday - 1]],
              values: weekValues,
              color: AppColors.secondary,
              target: goal.toDouble(),
              height: 160,
              rangeLabel: '0 — Hedef: ${goal}ml',
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Bu hafta ortalama ${weekAvg.round()} ml/gün',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
