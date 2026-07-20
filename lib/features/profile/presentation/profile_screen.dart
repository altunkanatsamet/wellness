import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../shared/providers/app_strings.dart';
import 'providers/profile_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final name = ref.watch(profileNameProvider);
    final stats = ref.watch(profileStatsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.profile),
        actions: [
          IconButton(icon: const Icon(Icons.settings_outlined), onPressed: () => context.push('/settings')),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.huge),
        children: [
          Center(
            child: Column(
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    boxShadow: AppShadows.glow(AppColors.primary),
                  ),
                  child: Center(
                    child: Text(
                      name.isNotEmpty ? name[0].toUpperCase() : '?',
                      style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(name, style: Theme.of(context).textTheme.headlineMedium),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxxl),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppSpacing.md,
            crossAxisSpacing: AppSpacing.md,
            childAspectRatio: 1.5,
            children: [
              _statCard(context, Icons.task_alt_rounded, 'Toplam Görev', '${stats.totalTasksDone}', AppColors.primary),
              _statCard(context, Icons.water_drop_rounded, 'Toplam Su', '${stats.totalWaterLiters} L', AppColors.secondary),
              _statCard(context, Icons.trending_down_rounded, 'Kilo Değişimi', '${stats.totalWeightLossKg.toStringAsFixed(1)} kg', AppColors.tertiary),
              _statCard(context, Icons.local_fire_department_rounded, 'En Uzun Seri', '${stats.longestHabitStreak} gün', AppColors.success),
            ],
          ),
          const SizedBox(height: AppSpacing.xxxl),
          Text('Rozetler', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Wrap(
              spacing: AppSpacing.lg,
              runSpacing: AppSpacing.lg,
              children: List.generate(6, (i) {
                final unlocked = i < stats.badgeCount;
                final icons = [
                  Icons.emoji_events_rounded,
                  Icons.local_fire_department_rounded,
                  Icons.water_drop_rounded,
                  Icons.bolt_rounded,
                  Icons.star_rounded,
                  Icons.military_tech_rounded,
                ];
                return Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: unlocked ? AppColors.primary.withValues(alpha: 0.12) : context.colors.surfaceAlt,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icons[i], color: unlocked ? AppColors.primary : context.colors.textTertiary),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(BuildContext context, IconData icon, String label, String value, Color color) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const Spacer(),
          Text(value, style: Theme.of(context).textTheme.titleLarge),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
