import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_bar_chart.dart';
import '../../../core/widgets/app_line_chart.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/utils/date_utils.dart';
import '../../../shared/providers/app_strings.dart';
import '../../nutrition/presentation/providers/nutrition_providers.dart';
import '../../water/presentation/providers/water_providers.dart';
import '../../weight/presentation/providers/weight_providers.dart';
import '../../planner/presentation/providers/task_providers.dart';
import '../../habits/presentation/providers/habit_providers.dart';

/// Başka ekranlardan (ör. Su → "Detaylar") İstatistik'i belirli bir sekmede
/// açmak için: bunu ayarla, sonra /stats'a git.
final statsInitialTabProvider = StateProvider<int?>((ref) => null);

class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  int _tab = 0;
  final _tabs = ['Kalori', 'Su', 'Kilo', 'Görevler'];

  @override
  void initState() {
    super.initState();
    final initial = ref.read(statsInitialTabProvider);
    if (initial != null) {
      _tab = initial;
      WidgetsBinding.instance.addPostFrameCallback((_) => ref.read(statsInitialTabProvider.notifier).state = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final days = AppDateUtils.lastNDays(7);

    return Scaffold(
      appBar: AppBar(title: Text(s.stats)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.md),
            child: Wrap(
              spacing: AppSpacing.sm,
              children: List.generate(_tabs.length, (i) {
                return ChoiceChip(
                  label: Text(_tabs[i]),
                  selected: _tab == i,
                  onSelected: (_) => setState(() => _tab = i),
                );
              }),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.huge),
              children: [
                AppCard(child: _buildChart(days)),
                const SizedBox(height: AppSpacing.sm),
                _buildChartSummary(context, days),
                const SizedBox(height: AppSpacing.xxl),
                _buildSummary(context, days),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChart(List<DateTime> days) {
    final labels = [for (final d in days) AppDateUtils.weekdaysTr[d.weekday - 1]];
    switch (_tab) {
      case 0:
        final repo = ref.watch(nutritionRepositoryProvider);
        final values = days.map((d) => repo.getMealsForDay(d).fold(0.0, (sum, m) => sum + m.calories)).toList();
        return AppBarChart(
          labels: labels,
          values: values,
          color: AppColors.tertiary,
          target: repo.calorieGoal,
          height: 220,
          rangeLabel: '0 — Hedef: ${repo.calorieGoal.round()} kcal',
        );
      case 1:
        final repo = ref.watch(waterRepositoryProvider);
        final goal = ref.watch(waterGoalProvider);
        final values = days.map((d) => repo.totalForDay(d).toDouble()).toList();
        return AppBarChart(
          labels: labels,
          values: values,
          color: AppColors.secondary,
          target: goal.toDouble(),
          height: 220,
          rangeLabel: '0 — Hedef: ${goal}ml',
        );
      case 2:
        final entries = ref.watch(weightListProvider);
        if (entries.length < 2) {
          return const EmptyState(
            icon: Icons.show_chart_rounded,
            title: 'Trend için yeterli veri yok',
            message: 'En az 2 kilo kaydı ekleyince buradan gelişimini takip edebilirsin.',
          );
        }
        final weights = entries.map((e) => e.weightKg).toList();
        return AppLineChart(
          values: weights,
          color: AppColors.primary,
          height: 220,
          rangeLabel: '${weights.reduce((a, b) => a < b ? a : b).toStringAsFixed(1)} — '
              '${weights.reduce((a, b) => a > b ? a : b).toStringAsFixed(1)} kg',
        );
      case 3:
        final tasks = ref.watch(taskListProvider);
        final values = days.map((d) => tasks.where((t) => AppDateUtils.isSameDay(t.date, d) && t.done).length.toDouble()).toList();
        return AppBarChart(
          labels: labels,
          values: values,
          color: AppColors.primary,
          height: 220,
        );
      default:
        return const SizedBox();
    }
  }

  Widget _buildChartSummary(BuildContext context, List<DateTime> days) {
    final style = Theme.of(context).textTheme.bodySmall;
    switch (_tab) {
      case 0:
        final repo = ref.watch(nutritionRepositoryProvider);
        final belowGoalDays = days.where((d) => repo.getMealsForDay(d).fold(0.0, (sum, m) => sum + m.calories) < repo.calorieGoal).length;
        return Text('Bu hafta $belowGoalDays gün hedefin altında kaldın', style: style);
      case 1:
        final repo = ref.watch(waterRepositoryProvider);
        final values = days.map((d) => repo.totalForDay(d).toDouble()).toList();
        final avg = values.reduce((a, b) => a + b) / values.length;
        return Text('Bu hafta ortalama ${avg.round()} ml/gün', style: style);
      case 2:
        final entries = ref.watch(weightListProvider);
        if (entries.length < 2) return const SizedBox.shrink();
        final recent = entries.where((e) => e.date.isAfter(DateTime.now().subtract(const Duration(days: 7)))).toList();
        final compare = recent.length >= 2 ? recent : entries;
        final delta = compare.last.weightKg - compare.first.weightKg;
        final sign = delta > 0 ? '+' : '';
        return Text('Son 7 günde $sign${delta.toStringAsFixed(1)} kg değişim', style: style);
      case 3:
        final tasks = ref.watch(taskListProvider);
        final doneThisWeek = days.fold(0, (sum, d) => sum + tasks.where((t) => AppDateUtils.isSameDay(t.date, d) && t.done).length);
        return Text('Bu hafta $doneThisWeek görev tamamladın', style: style);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildSummary(BuildContext context, List<DateTime> days) {
    final habits = ref.watch(habitListProvider);
    final habitRepo = ref.watch(habitRepositoryProvider);
    final tasks = ref.watch(taskListProvider);
    final doneCount = tasks.where((t) => t.done).length;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Özet', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          _summaryRow(context, 'Tamamlanan görev', '$doneCount'),
          _summaryRow(context, 'Aktif alışkanlık', '${habits.length}'),
          if (habits.isNotEmpty)
            _summaryRow(context, 'En uzun seri', '${habits.map((h) => habitRepo.currentStreak(h.id)).reduce((a, b) => a > b ? a : b)} gün'),
        ],
      ),
    );
  }

  Widget _summaryRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          Text(value, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}
