import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_input.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/animated_progress_ring.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/utils/date_utils.dart';
import '../../../shared/providers/app_strings.dart';
import 'providers/habit_providers.dart';
import '../domain/habit_model.dart';

/// Alışkanlık ikon anahtarını (HabitModel.icon) IconData'ya çevirir.
IconData habitIconOf(String key) => switch (key) {
      'meditation' => Icons.self_improvement_rounded,
      'workout' => Icons.fitness_center_rounded,
      'book' => Icons.menu_book_rounded,
      'water' => Icons.water_drop_rounded,
      'run' => Icons.directions_run_rounded,
      'sleep' => Icons.bedtime_rounded,
      'food' => Icons.restaurant_rounded,
      _ => Icons.check_circle_rounded,
    };

const List<String> _iconChoices = ['meditation', 'workout', 'book', 'water', 'run', 'sleep', 'food', 'check'];

class HabitsScreen extends ConsumerWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final habits = ref.watch(habitListProvider);
    final repo = ref.watch(habitRepositoryProvider);
    final today = DateTime.now();

    return Scaffold(
      appBar: AppBar(title: Text(s.habits)),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => _showAddHabitSheet(context, ref),
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
      body: habits.isEmpty
          ? Center(
              child: EmptyState(
                icon: Icons.emoji_events_outlined,
                title: 'Henüz alışkanlık eklemedin',
                message: 'Takip etmek istediğin bir alışkanlık ekleyerek başla.',
                actionLabel: 'Yeni Alışkanlık',
                onAction: () => _showAddHabitSheet(context, ref),
              ),
            )
          : _buildContent(context, ref, habits, repo, today),
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref, List<HabitModel> habits, dynamic repo, DateTime today) {
    final todayDone = habits.where((h) => repo.isDoneOn(h.id, today)).length;
    final todayPct = habits.isEmpty ? 0.0 : todayDone / habits.length;
    final maxStreak = habits.map((h) => repo.currentStreak(h.id) as int).fold(0, (a, b) => a > b ? a : b);

    // Haftalık hedef: son 7 gün × alışkanlık sayısı olası tamamlama.
    final week = AppDateUtils.lastNDays(7);
    var weeklyDone = 0;
    for (final h in habits) {
      weeklyDone += week.where((d) => repo.isDoneOn(h.id, d)).length;
    }
    final weeklyPossible = habits.length * 7;

    final heroMsg = switch (todayPct) {
      1.0 => 'Muhteşem! Bugünün hepsi tamam.',
      >= 0.5 => 'Harika ilerleme!',
      > 0 => 'İyi başlangıç!',
      _ => 'Hadi bugüne başlayalım.',
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.huge),
      children: [
        // Hero: bugünün tamamlanma yüzdesi
        AppCard(
          color: context.colors.surfaceAlt,
          child: Column(
            children: [
              AnimatedProgressRing(
                progress: todayPct,
                size: 148,
                strokeWidth: 12,
                gradientColors: const [AppColors.primary, AppColors.primaryBright],
                center: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('%${(todayPct * 100).round()}', style: Theme.of(context).textTheme.displaySmall),
                    Text('Bugün', style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(heroMsg, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text('Bugün ${habits.length} alışkanlıktan $todayDone\'i tamamlandı.',
                  style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
              if (maxStreak > 0) ...[
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                  decoration: BoxDecoration(color: AppColors.calorie.withValues(alpha: 0.12), borderRadius: AppRadius.pillR),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.local_fire_department_rounded, size: 16, color: AppColors.calorie),
                      const SizedBox(width: AppSpacing.xs),
                      Text('$maxStreak Günlük Seri',
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(color: AppColors.calorie)),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        // Haftalık Hedef
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Haftalık Hedef', style: Theme.of(context).textTheme.titleMedium),
                  const Spacer(),
                  const Icon(Icons.emoji_events_rounded, color: AppColors.tertiary, size: 22),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text('$weeklyDone/$weeklyPossible', style: Theme.of(context).textTheme.displaySmall),
              Text('Tamamlanan alışkanlıklar', style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: AppSpacing.md),
              ClipRRect(
                borderRadius: AppRadius.pillR,
                child: LinearProgressIndicator(
                  value: weeklyPossible == 0 ? 0 : (weeklyDone / weeklyPossible).clamp(0, 1).toDouble(),
                  minHeight: 8,
                  backgroundColor: context.colors.surfaceAlt,
                  valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text('Alışkanlıklarım', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSpacing.md),
        ...habits.map((h) {
          final done = repo.isDoneOn(h.id, today);
          final streak = repo.currentStreak(h.id) as int;
          final rate = repo.completionRateLast30Days(h.id) as double;
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Dismissible(
              key: ValueKey(h.id),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: AppSpacing.lg),
                decoration: BoxDecoration(color: AppColors.error.withValues(alpha: 0.15), borderRadius: AppRadius.lgR),
                child: const Icon(Icons.delete_outline, color: AppColors.error),
              ),
              onDismissed: (_) => ref.read(habitListProvider.notifier).remove(h.id),
              child: AppCard(
                onTap: () => ref.read(habitListProvider.notifier).toggleToday(h.id),
                child: Row(
                  children: [
                    IconBadge(icon: habitIconOf(h.icon), color: AppColors.primary, filled: done),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            h.title,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  decoration: done ? TextDecoration.lineThrough : null,
                                  color: done ? context.colors.textTertiary : null,
                                ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(Icons.local_fire_department_rounded, size: 14, color: AppColors.calorie),
                              const SizedBox(width: 2),
                              Text('$streak · %${(rate * 100).round()} (30g)', style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ],
                      ),
                    ),
                    AnimatedContainer(
                      duration: AppDurations.fast,
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: done ? AppColors.primary : Colors.transparent,
                        border: Border.all(color: done ? AppColors.primary : context.colors.border, width: 2),
                      ),
                      child: Icon(done ? Icons.check_rounded : Icons.add_rounded,
                          size: 18, color: done ? Colors.white : context.colors.textTertiary),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  void _showAddHabitSheet(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    var iconKey = 'meditation';
    AppBottomSheet.show(
      context,
      title: 'Yeni Alışkanlık',
      child: StatefulBuilder(builder: (context, setSheetState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppInput(label: 'Alışkanlık', hint: 'ör. 10.000 adım, kitap oku, meditasyon', controller: controller),
            const SizedBox(height: AppSpacing.lg),
            Text('İkon', style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: _iconChoices.map((key) {
                final selected = iconKey == key;
                return GestureDetector(
                  onTap: () => setSheetState(() => iconKey = key),
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: selected ? AppColors.primary : Colors.transparent, width: 2),
                    ),
                    child: IconBadge(icon: habitIconOf(key), color: AppColors.primary, size: 40, filled: selected),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.xxl),
            AppButton(
              label: 'Ekle',
              icon: Icons.add_rounded,
              fullWidth: true,
              size: AppButtonSize.large,
              onPressed: () {
                if (controller.text.trim().isEmpty) return;
                ref.read(habitListProvider.notifier).add(controller.text.trim(), icon: iconKey);
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      }),
    );
  }
}
