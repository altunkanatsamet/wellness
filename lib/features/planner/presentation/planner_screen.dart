import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_input.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/app_segmented_control.dart';
import '../../../core/utils/date_utils.dart';
import '../../../shared/providers/app_strings.dart';
import 'providers/task_providers.dart';
import 'widgets/day_timeline.dart';
import 'widgets/month_grid.dart';
import '../domain/task_model.dart';

enum _PlannerView { day, week, month }

class PlannerScreen extends ConsumerStatefulWidget {
  const PlannerScreen({super.key});

  @override
  ConsumerState<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends ConsumerState<PlannerScreen> {
  DateTime _selectedDay = DateTime.now();
  _PlannerView _view = _PlannerView.day;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(s.planner)),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => _showAddTaskSheet(context),
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.md, AppSpacing.xl, 0),
            child: AppSegmentedControl<_PlannerView>(
              value: _view,
              options: _PlannerView.values,
              labelBuilder: (v) => switch (v) {
                _PlannerView.day => 'Gün',
                _PlannerView.week => 'Hafta',
                _PlannerView.month => 'Ay',
              },
              onChanged: (v) => setState(() => _view = v),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(child: _buildBody(context)),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    switch (_view) {
      case _PlannerView.day:
        return Column(
          children: [
            _WeekStrip(selectedDay: _selectedDay, onSelect: (d) => setState(() => _selectedDay = d)),
            const SizedBox(height: AppSpacing.sm),
            Expanded(child: DayTimeline(day: _selectedDay)),
          ],
        );
      case _PlannerView.week:
        final tasks = ref.watch(tasksForDayProvider(_selectedDay));
        return Column(
          children: [
            _WeekStrip(selectedDay: _selectedDay, onSelect: (d) => setState(() => _selectedDay = d), showSummary: true),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: tasks.isEmpty
                  ? Center(
                      child: EmptyState(
                        icon: Icons.event_available_rounded,
                        title: 'Bu gün için görev yok',
                        actionLabel: 'Görev Ekle',
                        onAction: () => _showAddTaskSheet(context),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.huge),
                      itemCount: tasks.length,
                      itemBuilder: (context, i) => _taskCard(context, tasks[i]),
                    ),
            ),
          ],
        );
      case _PlannerView.month:
        final tasks = ref.watch(tasksForDayProvider(_selectedDay));
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.huge),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MonthGrid(
                month: _selectedDay,
                selectedDay: _selectedDay,
                onSelectDay: (d) => setState(() => _selectedDay = d),
              ),
              const SizedBox(height: AppSpacing.xxl),
              Text(AppDateUtils.formatFullTr(_selectedDay), style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.md),
              if (tasks.isEmpty)
                EmptyState(
                  icon: Icons.event_available_rounded,
                  title: 'Bu gün için görev yok',
                  actionLabel: 'Görev Ekle',
                  onAction: () => _showAddTaskSheet(context),
                )
              else
                ...tasks.map((t) => Padding(padding: const EdgeInsets.only(bottom: AppSpacing.md), child: _taskCard(context, t))),
            ],
          ),
        );
    }
  }

  Widget _taskCard(BuildContext context, TaskModel t) {
    return Dismissible(
      key: ValueKey(t.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppSpacing.lg),
        decoration: BoxDecoration(color: AppColors.error.withValues(alpha: 0.15), borderRadius: AppRadius.lgR),
        child: const Icon(Icons.delete_outline, color: AppColors.error),
      ),
      onDismissed: (_) => ref.read(taskListProvider.notifier).remove(t.id),
      child: AppCard(
        onTap: () => ref.read(taskListProvider.notifier).toggle(t.id),
        child: Row(
          children: [
            AnimatedContainer(
              duration: AppDurations.fast,
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: t.done ? AppColors.success : Colors.transparent,
                border: Border.all(color: t.done ? AppColors.success : _priorityColor(t.priority), width: 2),
              ),
              child: t.done ? const Icon(Icons.check_rounded, size: 16, color: Colors.white) : null,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.title,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          decoration: t.done ? TextDecoration.lineThrough : null,
                          color: t.done ? context.colors.textTertiary : null,
                        ),
                  ),
                  if (t.note != null && t.note!.isNotEmpty)
                    Text(t.note!, style: Theme.of(context).textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            if (!t.isAllDay) ...[
              Text(TimeOfDay.fromDateTime(t.date).format(context), style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(width: AppSpacing.sm),
            ],
            if (t.repeatRule != null) Icon(Icons.repeat_rounded, size: 16, color: context.colors.textTertiary),
          ],
        ),
      ),
    );
  }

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

  void _showAddTaskSheet(BuildContext context) {
    final titleController = TextEditingController();
    TaskPriority priority = TaskPriority.medium;
    TaskCategory category = TaskCategory.personal;
    String? repeatRule;
    bool isAllDay = true;
    TimeOfDay selectedTime = TimeOfDay.now();

    AppBottomSheet.show(
      context,
      title: 'Yeni Görev',
      child: StatefulBuilder(
        builder: (context, setSheetState) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppInput(label: 'Başlık', hint: 'Ne yapman gerekiyor?', controller: titleController),
              const SizedBox(height: AppSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Tüm gün', style: Theme.of(context).textTheme.labelMedium),
                  Switch(
                    value: isAllDay,
                    onChanged: (v) => setSheetState(() => isAllDay = v),
                    activeThumbColor: AppColors.primary,
                  ),
                ],
              ),
              if (!isAllDay)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: GestureDetector(
                    onTap: () async {
                      final picked = await showTimePicker(context: context, initialTime: selectedTime);
                      if (picked != null) setSheetState(() => selectedTime = picked);
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                      decoration: BoxDecoration(color: context.colors.surfaceAlt, borderRadius: AppRadius.mdR),
                      child: Row(
                        children: [
                          Icon(Icons.schedule_rounded, size: 18, color: context.colors.textSecondary),
                          const SizedBox(width: AppSpacing.sm),
                          Text('Saat: ${selectedTime.format(context)}', style: Theme.of(context).textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.lg),
              Text('Öncelik', style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                children: TaskPriority.values.map((p) {
                  final selected = priority == p;
                  return ChoiceChip(
                    label: Text(p == TaskPriority.high ? 'Yüksek' : p == TaskPriority.medium ? 'Orta' : 'Düşük'),
                    selected: selected,
                    onSelected: (_) => setSheetState(() => priority = p),
                    selectedColor: AppColors.primary.withValues(alpha: 0.15),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Tekrar', style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  ChoiceChip(label: const Text('Yok'), selected: repeatRule == null, onSelected: (_) => setSheetState(() => repeatRule = null)),
                  ChoiceChip(label: const Text('Her gün'), selected: repeatRule == 'daily', onSelected: (_) => setSheetState(() => repeatRule = 'daily')),
                  ChoiceChip(label: const Text('Hafta içi'), selected: repeatRule == 'weekdays', onSelected: (_) => setSheetState(() => repeatRule = 'weekdays')),
                  ChoiceChip(label: const Text('Her hafta'), selected: repeatRule == 'weekly', onSelected: (_) => setSheetState(() => repeatRule = 'weekly')),
                ],
              ),
              const SizedBox(height: AppSpacing.xxl),
              AppButton(
                label: 'Kaydet',
                fullWidth: true,
                size: AppButtonSize.large,
                onPressed: () {
                  if (titleController.text.trim().isEmpty) return;
                  final date = isAllDay
                      ? AppDateUtils.dateOnly(_selectedDay)
                      : DateTime(_selectedDay.year, _selectedDay.month, _selectedDay.day, selectedTime.hour, selectedTime.minute);
                  ref.read(taskListProvider.notifier).add(TaskModel(
                        id: uuid.v4(),
                        title: titleController.text.trim(),
                        date: date,
                        priority: priority,
                        category: category,
                        repeatRule: repeatRule,
                        isAllDay: isAllDay,
                      ));
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _WeekStrip extends ConsumerWidget {
  final DateTime selectedDay;
  final ValueChanged<DateTime> onSelect;
  final bool showSummary;

  const _WeekStrip({required this.selectedDay, required this.onSelect, this.showSummary = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weekDays = AppDateUtils.lastNDays(7, end: DateTime.now().add(const Duration(days: 3)));
    return SizedBox(
      height: showSummary ? 96 : 84,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.sm),
        scrollDirection: Axis.horizontal,
        itemCount: weekDays.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, i) {
          final day = weekDays[i];
          final selected = AppDateUtils.isSameDay(day, selectedDay);
          final isToday = AppDateUtils.isSameDay(day, DateTime.now());
          final tasks = showSummary ? ref.watch(tasksForDayProvider(day)) : const <TaskModel>[];
          final doneCount = tasks.where((t) => t.done).length;

          return GestureDetector(
            onTap: () => onSelect(day),
            child: AnimatedContainer(
              duration: AppDurations.fast,
              width: 56,
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : context.colors.surfaceAlt,
                borderRadius: AppRadius.lgR,
                border: isToday && !selected ? Border.all(color: AppColors.primary, width: 1.5) : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    AppDateUtils.weekdaysTr[day.weekday - 1],
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: selected ? Colors.white70 : context.colors.textSecondary,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${day.day}',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(color: selected ? Colors.white : null),
                  ),
                  if (showSummary && tasks.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      '$doneCount/${tasks.length}',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: selected ? Colors.white70 : context.colors.textTertiary,
                          ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
