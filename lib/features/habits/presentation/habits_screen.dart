import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_input.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../shared/providers/app_strings.dart';
import 'providers/habit_providers.dart';
import 'widgets/habit_heatmap.dart';

class HabitsScreen extends ConsumerWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final habits = ref.watch(habitListProvider);
    final repo = ref.watch(habitRepositoryProvider);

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
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.huge),
              itemCount: habits.length,
              itemBuilder: (context, i) {
                final h = habits[i];
                final today = DateTime.now();
                final done = repo.isDoneOn(h.id, today);
                final streak = repo.currentStreak(h.id);
                final rate = repo.completionRateLast30Days(h.id);

                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                  child: AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(h.title, style: Theme.of(context).textTheme.titleLarge),
                                  const SizedBox(height: 2),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.local_fire_department_rounded, size: 14, color: context.colors.textTertiary),
                                      const SizedBox(width: 2),
                                      Text('$streak ${s.streak} · %${(rate * 100).round()} (30g)', style: Theme.of(context).textTheme.bodySmall),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () => ref.read(habitListProvider.notifier).toggleToday(h.id),
                              child: AnimatedContainer(
                                duration: AppDurations.fast,
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: done ? AppColors.success : Colors.transparent,
                                  border: Border.all(color: done ? AppColors.success : context.colors.border, width: 2),
                                ),
                                child: Icon(done ? Icons.check_rounded : Icons.circle_outlined, color: done ? Colors.white : context.colors.textTertiary),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        HabitHeatmap(isDone: (d) => repo.isDoneOn(h.id, d)),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () => ref.read(habitListProvider.notifier).remove(h.id),
                            child: Text(s.delete, style: const TextStyle(color: AppColors.error)),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _showAddHabitSheet(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    AppBottomSheet.show(
      context,
      title: 'Yeni Alışkanlık',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppInput(label: 'Alışkanlık', hint: 'ör. 10.000 adım, kitap oku, meditasyon', controller: controller),
          const SizedBox(height: AppSpacing.xxl),
          AppButton(
            label: 'Ekle',
            fullWidth: true,
            size: AppButtonSize.large,
            onPressed: () {
              if (controller.text.trim().isEmpty) return;
              ref.read(habitListProvider.notifier).add(controller.text.trim());
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}
