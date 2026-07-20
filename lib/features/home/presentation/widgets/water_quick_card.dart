import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/animated_progress_ring.dart';
import '../../../water/presentation/providers/water_providers.dart';

const int _quickAddMl = 250;

/// Ana sayfada tam genişlikte su bandı: solda büyük "X L" + hedef/oran,
/// sağda küçük ring ve hızlı -/+ butonları.
class WaterQuickCard extends ConsumerWidget {
  const WaterQuickCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalMl = ref.watch(waterTodayTotalProvider);
    final goalMl = ref.watch(waterGoalProvider);
    final ratio = goalMl == 0 ? 0.0 : (totalMl / goalMl).clamp(0, 1.0).toDouble();
    final percent = goalMl == 0 ? 0 : (totalMl / goalMl * 100).round();
    final repo = ref.watch(waterRepositoryProvider);
    final hasTodayEntry = repo.getForDay(DateTime.now()).isNotEmpty;

    return AppCard(
      onTap: () => context.push('/water'),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.water_drop_rounded, size: 16, color: AppColors.secondary),
                    const SizedBox(width: AppSpacing.xs),
                    Text('Su', style: Theme.of(context).textTheme.labelMedium),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text('${(totalMl / 1000).toStringAsFixed(1)} L', style: Theme.of(context).textTheme.displaySmall),
                const SizedBox(height: 2),
                Text(
                  '${(goalMl / 1000).toStringAsFixed(1)} L Günlük Hedef · %$percent Tamamlandı',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          AnimatedProgressRing(
            progress: ratio,
            size: 56,
            strokeWidth: 6,
            gradientColors: AppColors.waterGradient,
            center: const Icon(Icons.water_drop_rounded, color: AppColors.secondary, size: 18),
          ),
          const SizedBox(width: AppSpacing.md),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _RoundIconButton(
                icon: Icons.remove_rounded,
                onTap: hasTodayEntry
                    ? () {
                        final entries = repo.getForDay(DateTime.now());
                        if (entries.isNotEmpty) {
                          ref.read(waterProvider.notifier).remove(entries.last.id);
                        }
                      }
                    : null,
              ),
              const SizedBox(height: AppSpacing.xs),
              _RoundIconButton(
                icon: Icons.add_rounded,
                filled: true,
                onTap: () => ref.read(waterProvider.notifier).addAmount(_quickAddMl),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final bool filled;

  const _RoundIconButton({required this.icon, this.onTap, this.filled = false});

  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null;
    return Material(
      color: filled ? AppColors.secondary.withValues(alpha: disabled ? 0.3 : 1) : context.colors.surfaceAlt,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 32,
          height: 32,
          child: Icon(icon, size: 18, color: filled ? Colors.white : context.colors.textSecondary),
        ),
      ),
    );
  }
}
