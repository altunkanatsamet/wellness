import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/app_button.dart';
import '../../domain/task_model.dart';
import '../providers/task_providers.dart';

const double _hourHeight = 64.0;
const int _assumedDurationMinutes = 60;
const double _hourLabelWidth = 52.0;

int _minutesOf(DateTime d) => d.hour * 60 + d.minute;

class _PositionedTask {
  final TaskModel task;
  final int column;
  final int clusterColumns;
  _PositionedTask(this.task, this.column, this.clusterColumns);
}

List<_PositionedTask> _layoutTasks(List<TaskModel> timed) {
  final sorted = [...timed]..sort((a, b) => _minutesOf(a.date).compareTo(_minutesOf(b.date)));
  final result = <_PositionedTask>[];
  int i = 0;
  while (i < sorted.length) {
    var clusterEnd = _minutesOf(sorted[i].date) + _assumedDurationMinutes;
    var j = i + 1;
    while (j < sorted.length && _minutesOf(sorted[j].date) < clusterEnd) {
      final end = _minutesOf(sorted[j].date) + _assumedDurationMinutes;
      if (end > clusterEnd) clusterEnd = end;
      j++;
    }
    final cluster = sorted.sublist(i, j);
    final columnEndMinutes = <int>[];
    final colOf = <TaskModel, int>{};
    for (final t in cluster) {
      final start = _minutesOf(t.date);
      final end = start + _assumedDurationMinutes;
      var assigned = -1;
      for (var c = 0; c < columnEndMinutes.length; c++) {
        if (columnEndMinutes[c] <= start) {
          assigned = c;
          break;
        }
      }
      if (assigned == -1) {
        assigned = columnEndMinutes.length;
        columnEndMinutes.add(end);
      } else {
        columnEndMinutes[assigned] = end;
      }
      colOf[t] = assigned;
    }
    final clusterColumns = columnEndMinutes.length;
    for (final t in cluster) {
      result.add(_PositionedTask(t, colOf[t]!, clusterColumns));
    }
    i = j;
  }
  return result;
}

/// Bir günün saat saat ajanda görünümü: solda saat cetveli, üstte "tüm gün"
/// şeridi, ortada saatlere yerleştirilmiş görev kartları ve bugün için
/// "şimdi" çizgisi.
class DayTimeline extends ConsumerWidget {
  final DateTime day;
  const DayTimeline({super.key, required this.day});

  Color _priorityColor(TaskPriority p) {
    switch (p) {
      case TaskPriority.high:
        return AppColors.error;
      case TaskPriority.medium:
        return AppColors.warning;
      case TaskPriority.low:
        return AppColors.info;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(tasksForDayProvider(day));
    final allDay = tasks.where((t) => t.isAllDay).toList();
    final timed = tasks.where((t) => !t.isAllDay).toList();
    final positioned = _layoutTasks(timed);

    final now = DateTime.now();
    final isToday = day.year == now.year && day.month == now.month && day.day == now.day;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (allDay.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.md, AppSpacing.xl, AppSpacing.sm),
            child: Text('Tüm gün', style: Theme.of(context).textTheme.labelMedium),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: allDay.map((t) {
                return _AllDayChip(
                  task: t,
                  color: _priorityColor(t.priority),
                  onTap: () => _openTaskDetail(context, ref, t),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Divider(height: 1, color: context.colors.border),
        ],
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: AppSpacing.huge),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final laneWidth = constraints.maxWidth - _hourLabelWidth - AppSpacing.xl;
                return SizedBox(
                  height: _hourHeight * 24,
                  child: Stack(
                    children: [
                      for (var h = 0; h < 24; h++)
                        Positioned(
                          top: h * _hourHeight,
                          left: 0,
                          right: 0,
                          height: _hourHeight,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: _hourLabelWidth,
                                child: Padding(
                                  padding: const EdgeInsets.only(left: AppSpacing.lg, top: 2),
                                  child: Text('${h.toString().padLeft(2, '0')}:00', style: Theme.of(context).textTheme.bodySmall),
                                ),
                              ),
                              Expanded(
                                child: Container(
                                  margin: const EdgeInsets.only(right: AppSpacing.xl),
                                  decoration: BoxDecoration(border: Border(top: BorderSide(color: context.colors.border, width: 1))),
                                ),
                              ),
                            ],
                          ),
                        ),
                      for (final p in positioned)
                        Positioned(
                          top: (_minutesOf(p.task.date) / 60) * _hourHeight + 2,
                          left: _hourLabelWidth + p.column * (laneWidth / p.clusterColumns),
                          width: (laneWidth / p.clusterColumns) - AppSpacing.xs,
                          height: (_assumedDurationMinutes / 60) * _hourHeight - 4,
                          child: _TaskBlock(
                            task: p.task,
                            color: _priorityColor(p.task.priority),
                            onTap: () => _openTaskDetail(context, ref, p.task),
                            onLongPress: () => _quickChangeTime(context, ref, p.task),
                          ),
                        ),
                      if (isToday)
                        Positioned(
                          top: (now.hour + now.minute / 60) * _hourHeight,
                          left: _hourLabelWidth - 4,
                          right: AppSpacing.xl,
                          child: Row(
                            children: [
                              Container(width: 8, height: 8, decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.error)),
                              Expanded(child: Container(height: 1.5, color: AppColors.error)),
                            ],
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _quickChangeTime(BuildContext context, WidgetRef ref, TaskModel task) async {
    final picked = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(task.date));
    if (picked == null) return;
    final newDate = DateTime(task.date.year, task.date.month, task.date.day, picked.hour, picked.minute);
    await ref.read(taskListProvider.notifier).update(task.copyWith(date: newDate, isAllDay: false));
  }

  void _openTaskDetail(BuildContext context, WidgetRef ref, TaskModel task) {
    AppBottomSheet.show(
      context,
      title: task.title,
      child: StatefulBuilder(builder: (context, setSheetState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (task.note != null && task.note!.isNotEmpty) ...[
              Text(task.note!, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.lg),
            ],
            Row(
              children: [
                Icon(task.isAllDay ? Icons.today_rounded : Icons.schedule_rounded, size: 18, color: context.colors.textTertiary),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  task.isAllDay ? 'Tüm gün' : TimeOfDay.fromDateTime(task.date).format(context),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: task.done ? 'Tamamlanmadı yap' : 'Tamamlandı',
                    variant: AppButtonVariant.secondary,
                    onPressed: () {
                      ref.read(taskListProvider.notifier).toggle(task.id);
                      Navigator.of(context).pop();
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            if (!task.isAllDay)
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: 'Saati Değiştir',
                      variant: AppButtonVariant.secondary,
                      icon: Icons.schedule_rounded,
                      onPressed: () async {
                        Navigator.of(context).pop();
                        await _quickChangeTime(context, ref, task);
                      },
                    ),
                  ),
                ],
              ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Sil',
                    variant: AppButtonVariant.danger,
                    onPressed: () {
                      ref.read(taskListProvider.notifier).remove(task.id);
                      Navigator.of(context).pop();
                    },
                  ),
                ),
              ],
            ),
          ],
        );
      }),
    );
  }
}

class _TaskBlock extends StatelessWidget {
  final TaskModel task;
  final Color color;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _TaskBlock({required this.task, required this.color, required this.onTap, required this.onLongPress});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: AppRadius.smR,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 4),
          decoration: BoxDecoration(
            color: (task.done ? context.colors.textTertiary : color).withValues(alpha: 0.14),
            borderRadius: AppRadius.smR,
            border: Border(left: BorderSide(color: task.done ? context.colors.textTertiary : color, width: 3)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                TimeOfDay.fromDateTime(task.date).format(context),
                style: Theme.of(context).textTheme.labelSmall,
                maxLines: 1,
              ),
              Text(
                task.title,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      decoration: task.done ? TextDecoration.lineThrough : null,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AllDayChip extends StatelessWidget {
  final TaskModel task;
  final Color color;
  final VoidCallback onTap;

  const _AllDayChip({required this.task, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        decoration: BoxDecoration(
          color: (task.done ? context.colors.textTertiary : color).withValues(alpha: 0.14),
          borderRadius: AppRadius.pillR,
        ),
        child: Text(
          task.title,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                decoration: task.done ? TextDecoration.lineThrough : null,
              ),
        ),
      ),
    );
  }
}
