import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/date_utils.dart';
import '../providers/task_providers.dart';

/// Basit bir aylık takvim ızgarası: her hücrede gün numarası ve o günün
/// görev sayısını gösteren küçük bir rozet.
class MonthGrid extends ConsumerWidget {
  final DateTime month;
  final DateTime selectedDay;
  final ValueChanged<DateTime> onSelectDay;

  const MonthGrid({super.key, required this.month, required this.selectedDay, required this.onSelectDay});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final firstOfMonth = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leadingBlanks = firstOfMonth.weekday - 1;
    final today = DateTime.now();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: AppDateUtils.weekdaysTr
              .map((w) => Expanded(
                    child: Center(
                      child: Text(w, style: Theme.of(context).textTheme.bodySmall),
                    ),
                  ))
              .toList(),
        ),
        const SizedBox(height: AppSpacing.sm),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, mainAxisSpacing: AppSpacing.xs, crossAxisSpacing: AppSpacing.xs),
          itemCount: leadingBlanks + daysInMonth,
          itemBuilder: (context, i) {
            if (i < leadingBlanks) return const SizedBox.shrink();
            final day = DateTime(month.year, month.month, i - leadingBlanks + 1);
            final tasks = ref.watch(tasksForDayProvider(day));
            final isSelected = AppDateUtils.isSameDay(day, selectedDay);
            final isToday = AppDateUtils.isSameDay(day, today);
            final doneCount = tasks.where((t) => t.done).length;

            return GestureDetector(
              onTap: () => onSelectDay(day),
              child: AnimatedContainer(
                duration: AppDurations.fast,
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : context.colors.surfaceAlt,
                  borderRadius: AppRadius.smR,
                  border: isToday && !isSelected ? Border.all(color: AppColors.primary, width: 1.5) : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${day.day}',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(color: isSelected ? Colors.white : null),
                    ),
                    if (tasks.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.white.withValues(alpha: 0.25) : AppColors.primary.withValues(alpha: 0.12),
                          borderRadius: AppRadius.pillR,
                        ),
                        child: Text(
                          '$doneCount/${tasks.length}',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            color: isSelected ? Colors.white : AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
