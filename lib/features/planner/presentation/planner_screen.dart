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
import '../../../core/widgets/icon_badge.dart';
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
            if (t.isRepeating) Icon(Icons.repeat_rounded, size: 16, color: context.colors.textTertiary),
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
    const category = TaskCategory.personal;
    DateTime selectedDate = _selectedDay;
    bool isAllDay = false;
    TimeOfDay selectedTime = TimeOfDay.now();
    bool repeatEnabled = false;
    final Set<int> repeatDays = {};

    AppBottomSheet.show(
      context,
      title: 'Yeni Görev',
      child: StatefulBuilder(
        builder: (context, setSheetState) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppInput(label: 'Ne yapılması gerekiyor?', hint: 'örn. Sabah Meditasyonu', controller: titleController),
              const SizedBox(height: AppSpacing.lg),
              // Tarih + Saat yan yana
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _FieldBox(
                      label: 'Tarih',
                      icon: Icons.calendar_today_rounded,
                      value: AppDateUtils.formatShortTr(selectedDate),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime.now().subtract(const Duration(days: 365)),
                          lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
                        );
                        if (picked != null) setSheetState(() => selectedDate = picked);
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _FieldBox(
                      label: 'Saat',
                      icon: Icons.schedule_rounded,
                      value: isAllDay ? 'Tüm gün' : selectedTime.format(context),
                      onTap: () async {
                        final picked = await showTimePicker(context: context, initialTime: selectedTime);
                        if (picked != null) {
                          setSheetState(() {
                            selectedTime = picked;
                            isAllDay = false;
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Text('Tüm gün', style: Theme.of(context).textTheme.bodyMedium),
                  const Spacer(),
                  Switch(value: isAllDay, onChanged: (v) => setSheetState(() => isAllDay = v)),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Öncelik Seviyesi', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  for (final p in TaskPriority.values) ...[
                    Expanded(
                      child: _PriorityCard(
                        priority: p,
                        selected: priority == p,
                        onTap: () => setSheetState(() => priority = p),
                      ),
                    ),
                    if (p != TaskPriority.values.last) const SizedBox(width: AppSpacing.md),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              // Görevi Tekrarla kartı
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.repeat_rounded, color: AppColors.primary, size: 20),
                        const SizedBox(width: AppSpacing.sm),
                        Text('Görevi Tekrarla', style: Theme.of(context).textTheme.titleMedium),
                        const Spacer(),
                        Switch(
                          value: repeatEnabled,
                          onChanged: (v) => setSheetState(() {
                            repeatEnabled = v;
                            if (!v) repeatDays.clear();
                          }),
                        ),
                      ],
                    ),
                    if (repeatEnabled) ...[
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          for (var wd = 1; wd <= 7; wd++)
                            _DayCircle(
                              label: _weekdayLetters[wd - 1],
                              selected: repeatDays.contains(wd),
                              onTap: () => setSheetState(() {
                                repeatDays.contains(wd) ? repeatDays.remove(wd) : repeatDays.add(wd);
                              }),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Divider(height: 1, color: context.colors.border),
                      InkWell(
                        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Özel tekrarlama yakında kullanıma sunulacak.')),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                          child: Row(
                            children: [
                              Text('Özel tekrarlama...', style: Theme.of(context).textTheme.bodyMedium),
                              const Spacer(),
                              Icon(Icons.chevron_right_rounded, color: context.colors.textTertiary),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              AppButton(
                label: 'Görevi Kaydet',
                icon: Icons.check_circle_outline_rounded,
                fullWidth: true,
                size: AppButtonSize.large,
                onPressed: () {
                  if (titleController.text.trim().isEmpty) return;
                  final date = isAllDay
                      ? AppDateUtils.dateOnly(selectedDate)
                      : DateTime(selectedDate.year, selectedDate.month, selectedDate.day, selectedTime.hour, selectedTime.minute);
                  ref.read(taskListProvider.notifier).add(TaskModel(
                        id: uuid.v4(),
                        title: titleController.text.trim(),
                        date: date,
                        priority: priority,
                        category: category,
                        repeatDays: repeatEnabled ? Set<int>.from(repeatDays) : const {},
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

const List<String> _weekdayLetters = ['P', 'S', 'Ç', 'P', 'C', 'C', 'P'];

/// Tarih/Saat gibi dokunulabilir, etiketli değer kutusu.
class _FieldBox extends StatelessWidget {
  final String label;
  final IconData icon;
  final String value;
  final VoidCallback onTap;
  const _FieldBox({required this.label, required this.icon, required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: AppSpacing.sm),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
            decoration: BoxDecoration(
              color: context.colors.surfaceAlt,
              borderRadius: AppRadius.mdR,
              border: Border.all(color: context.colors.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(value, style: Theme.of(context).textTheme.bodyMedium, overflow: TextOverflow.ellipsis),
                ),
                Icon(icon, size: 18, color: context.colors.textTertiary),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Öncelik seçim kartı: IconBadge (gri/mavi/kırmızı) + etiket, seçiliyken mavi border.
class _PriorityCard extends StatelessWidget {
  final TaskPriority priority;
  final bool selected;
  final VoidCallback onTap;
  const _PriorityCard({required this.priority, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final (label, icon, color) = switch (priority) {
      TaskPriority.low => ('Düşük', Icons.keyboard_arrow_down_rounded, context.colors.textTertiary),
      TaskPriority.medium => ('Orta', Icons.density_medium_rounded, AppColors.primary),
      TaskPriority.high => ('Yüksek', Icons.priority_high_rounded, AppColors.error),
    };
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppDurations.fast,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary.withValues(alpha: 0.08) : Theme.of(context).cardColor,
          borderRadius: AppRadius.mdR,
          border: Border.all(color: selected ? AppColors.primary : context.colors.border, width: selected ? 1.5 : 1),
        ),
        child: Column(
          children: [
            IconBadge(icon: icon, color: color, size: 40),
            const SizedBox(height: AppSpacing.sm),
            Text(label, style: Theme.of(context).textTheme.labelMedium),
          ],
        ),
      ),
    );
  }
}

/// Haftanın günü seçim dairesi (tek harf).
class _DayCircle extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _DayCircle({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppDurations.fast,
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.primary.withValues(alpha: 0.12),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: selected ? Colors.white : AppColors.primary,
              ),
        ),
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
