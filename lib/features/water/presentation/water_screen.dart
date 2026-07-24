import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/animated_progress_ring.dart';
import '../../../core/widgets/app_bar_chart.dart';
import '../../../core/utils/date_utils.dart';
import '../../../shared/providers/app_strings.dart';
import '../../stats/presentation/stats_screen.dart';
import 'providers/water_providers.dart';

/// Hızlı ekle boyutları: (ml, etiket, ikon).
const List<(int, String, IconData)> _quickSizes = [
  (250, 'Bardak', Icons.local_drink_rounded),
  (500, 'Şişe', Icons.sports_bar_rounded),
  (350, 'Kupa', Icons.local_cafe_rounded),
];

class WaterScreen extends ConsumerStatefulWidget {
  const WaterScreen({super.key});

  @override
  ConsumerState<WaterScreen> createState() => _WaterScreenState();
}

class _WaterScreenState extends ConsumerState<WaterScreen> {
  int? _lastSize;

  @override
  Widget build(BuildContext context) {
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
          Text('Bugünkü Su Tüketimi', style: Theme.of(context).textTheme.headlineSmall, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.xl),
          Center(
            child: AnimatedProgressRing(
              progress: ratio.toDouble(),
              size: 220,
              strokeWidth: 18,
              gradientColors: AppColors.waterGradient,
              center: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.water_drop_rounded, color: AppColors.primary, size: 32),
                  const SizedBox(height: AppSpacing.sm),
                  Text('${(total / 1000).toStringAsFixed(1)} L', style: Theme.of(context).textTheme.displayMedium),
                  Text('${(goal / 1000).toStringAsFixed(1)} L hedeften', style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xxxl),
          // Hızlı ekle kartı
          AppCard(
            child: Column(
              children: [
                Text('HIZLI EKLE', style: Theme.of(context).textTheme.labelMedium?.copyWith(letterSpacing: 1.2)),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    for (var i = 0; i < _quickSizes.length; i++) ...[
                      Expanded(
                        child: _QuickAddCard(
                          size: _quickSizes[i],
                          selected: _lastSize == _quickSizes[i].$1,
                          onTap: () {
                            ref.read(waterProvider.notifier).addAmount(_quickSizes[i].$1);
                            setState(() => _lastSize = _quickSizes[i].$1);
                          },
                        ),
                      ),
                      if (i != _quickSizes.length - 1) const SizedBox(width: AppSpacing.md),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxxl),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.weeklyProgress, style: Theme.of(context).textTheme.titleLarge),
                          Text('Düzenli tüketim anahtardır', style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        ref.read(statsInitialTabProvider.notifier).state = 1; // Su sekmesi
                        context.go('/stats');
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Detaylar',
                              style: Theme.of(context).textTheme.labelLarge?.copyWith(color: AppColors.primary)),
                          const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.primary),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                AppBarChart(
                  labels: [for (final d in days) AppDateUtils.weekdaysTr[d.weekday - 1]],
                  values: weekValues,
                  color: AppColors.primary,
                  target: goal.toDouble(),
                  height: 160,
                  rangeLabel: '0 — Hedef: ${goal}ml',
                ),
                const SizedBox(height: AppSpacing.sm),
                Text('Bu hafta ortalama ${weekAvg.round()} ml/gün', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Su boyutu hızlı ekle kartı: seçiliyken dolu mavi.
class _QuickAddCard extends StatelessWidget {
  final (int, String, IconData) size;
  final bool selected;
  final VoidCallback onTap;
  const _QuickAddCard({required this.size, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : context.colors.textSecondary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppDurations.fast,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : context.colors.surfaceAlt,
          borderRadius: AppRadius.mdR,
        ),
        child: Column(
          children: [
            Icon(size.$3, color: fg, size: 24),
            const SizedBox(height: AppSpacing.sm),
            Text('${size.$1}ml', style: Theme.of(context).textTheme.titleSmall?.copyWith(color: fg)),
            Text(size.$2, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: fg)),
          ],
        ),
      ),
    );
  }
}
