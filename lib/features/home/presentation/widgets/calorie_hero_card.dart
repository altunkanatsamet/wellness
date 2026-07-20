import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/organic_pattern.dart';
import '../../../../core/widgets/animated_progress_ring.dart';
import '../../../../core/widgets/animated_counter.dart';
import 'meal_summary_row.dart';

/// Ana sayfadaki büyük, koyu kalori bütçesi hero kartı: organik daire deseni
/// üzerinde hedef etiketi, ortada büyük ring ("kaldı"/"aşıldı" mesajıyla),
/// yanlarda alınan/yakılan mini istatistikler ve altında öğün özeti.
class CalorieHeroCard extends StatelessWidget {
  final double eaten;
  final double burned;
  final double goal;
  final VoidCallback? onTap;

  const CalorieHeroCard({
    super.key,
    required this.eaten,
    required this.burned,
    required this.goal,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final net = eaten - burned;
    final remaining = goal - net;
    final over = remaining < 0;
    final ratio = goal == 0 ? 0.0 : (net / goal).clamp(0, 1.0).toDouble();
    final ringColors = over ? [AppColors.warning, AppColors.error] : AppColors.energyGradient;

    return AppCard(
      onTap: onTap,
      color: AppColors.secondary,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          OrganicPattern(color: Colors.white, borderRadius: AppRadius.lgR),
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Kalori Bütçesi', style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Colors.white70)),
                  Text('Hedef: ${goal.round()} kcal', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70)),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _MiniStatColumn(icon: Icons.restaurant_rounded, label: 'Alınan', value: eaten),
                  AnimatedProgressRing(
                    progress: ratio,
                    size: 172,
                    strokeWidth: 16,
                    gradientColors: ringColors,
                    backgroundColor: Colors.white.withValues(alpha: 0.08),
                    center: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedCounter(
                          value: remaining.abs(),
                          style: Theme.of(context).textTheme.displaySmall?.copyWith(color: Colors.white),
                        ),
                        Text(
                          over ? 'kcal aşıldı' : 'kcal kaldı',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: over ? AppColors.warning : Colors.white70,
                                fontWeight: over ? FontWeight.w600 : null,
                              ),
                        ),
                      ],
                    ),
                  ),
                  _MiniStatColumn(icon: Icons.local_fire_department_rounded, label: 'Yakılan', value: burned),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              Divider(height: 1, color: Colors.white.withValues(alpha: 0.12)),
              const SizedBox(height: AppSpacing.lg),
              const MealSummaryRow(onDark: true),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStatColumn extends StatelessWidget {
  final IconData icon;
  final String label;
  final double value;

  const _MiniStatColumn({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), shape: BoxShape.circle),
          child: Icon(icon, size: 16, color: Colors.white),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text('${value.round()}', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white)),
        Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70)),
      ],
    );
  }
}
