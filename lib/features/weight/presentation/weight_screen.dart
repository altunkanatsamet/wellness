import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_input.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_line_chart.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/utils/date_utils.dart';
import '../../../shared/providers/app_strings.dart';
import '../../profile/presentation/providers/profile_providers.dart';
import 'providers/weight_providers.dart';

class WeightScreen extends ConsumerWidget {
  const WeightScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final entries = ref.watch(weightListProvider);
    final latest = entries.isEmpty ? null : entries.last;
    final heightCm = ref.watch(profileRepositoryProvider).heightCm;
    final bmi = latest == null ? 0.0 : latest.weightKg / ((heightCm / 100) * (heightCm / 100));

    return Scaffold(
      appBar: AppBar(title: Text(s.weight)),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => _showAddWeightSheet(context, ref),
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.huge),
        children: [
          Row(
            children: [
              Expanded(
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.weight, style: Theme.of(context).textTheme.labelMedium),
                      const SizedBox(height: AppSpacing.xs),
                      Text(latest != null ? '${latest.weightKg.toStringAsFixed(1)} kg' : '—', style: Theme.of(context).textTheme.headlineMedium),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('BMI', style: Theme.of(context).textTheme.labelMedium),
                      const SizedBox(height: AppSpacing.xs),
                      Text(bmi > 0 ? bmi.toStringAsFixed(1) : '—', style: Theme.of(context).textTheme.headlineMedium),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxxl),
          Text(s.weeklyProgress, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: entries.length < 2
                ? EmptyState(
                    icon: Icons.show_chart_rounded,
                    title: 'Trend için yeterli veri yok',
                    message: 'En az 2 kilo kaydı ekleyince buradan gelişimini takip edebilirsin.',
                    actionLabel: 'Kayıt Ekle',
                    onAction: () => _showAddWeightSheet(context, ref),
                  )
                : AppLineChart(
                    values: entries.map((e) => e.weightKg).toList(),
                    color: AppColors.primary,
                    height: 200,
                    rangeLabel:
                        '${entries.map((e) => e.weightKg).reduce((a, b) => a < b ? a : b).toStringAsFixed(1)} — '
                        '${entries.map((e) => e.weightKg).reduce((a, b) => a > b ? a : b).toStringAsFixed(1)} kg',
                  ),
          ),
          if (entries.length >= 2) ...[
            const SizedBox(height: AppSpacing.sm),
            Builder(builder: (context) {
              final recent = entries.where((e) => e.date.isAfter(DateTime.now().subtract(const Duration(days: 7)))).toList();
              final compare = recent.length >= 2 ? recent : entries;
              final delta = compare.last.weightKg - compare.first.weightKg;
              final sign = delta > 0 ? '+' : '';
              return Text(
                'Son 7 günde $sign${delta.toStringAsFixed(1)} kg değişim',
                style: Theme.of(context).textTheme.bodySmall,
              );
            }),
          ],
          const SizedBox(height: AppSpacing.xxxl),
          Text('Geçmiş Kayıtlar', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          if (entries.isEmpty)
            AppCard(
              child: EmptyState(
                icon: Icons.monitor_weight_outlined,
                title: 'Henüz kilo kaydı yok',
                message: 'İlk kaydını ekleyerek takibe başla.',
                actionLabel: 'İlk kaydını ekle',
                onAction: () => _showAddWeightSheet(context, ref),
              ),
            ),
          ...entries.reversed.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AppCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${e.weightKg.toStringAsFixed(1)} kg', style: Theme.of(context).textTheme.titleMedium),
                            Text(AppDateUtils.formatShortTr(e.date), style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                      if (e.waistCm != null) Text('Bel: ${e.waistCm!.toStringAsFixed(0)}cm', style: Theme.of(context).textTheme.bodySmall),
                      IconButton(
                        icon: Icon(Icons.close_rounded, size: 18, color: context.colors.textTertiary),
                        onPressed: () => ref.read(weightListProvider.notifier).remove(e.id),
                      ),
                    ],
                  ),
                ),
              )),
        ],
      ),
    );
  }

  void _showAddWeightSheet(BuildContext context, WidgetRef ref) {
    final weightController = TextEditingController();
    final waistController = TextEditingController();
    final muscleController = TextEditingController();
    final fatController = TextEditingController();

    AppBottomSheet.show(
      context,
      title: 'Kilo Kaydet',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppInput(label: 'Kilo (kg)', controller: weightController, keyboardType: const TextInputType.numberWithOptions(decimal: true)),
          const SizedBox(height: AppSpacing.md),
          Row(children: [
            Expanded(child: AppInput(label: 'Bel çevresi (cm)', controller: waistController, keyboardType: TextInputType.number)),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: AppInput(label: 'Kas oranı (%)', controller: muscleController, keyboardType: TextInputType.number)),
          ]),
          const SizedBox(height: AppSpacing.md),
          AppInput(label: 'Yağ oranı (%)', controller: fatController, keyboardType: TextInputType.number),
          const SizedBox(height: AppSpacing.xxl),
          AppButton(
            label: 'Kaydet',
            fullWidth: true,
            size: AppButtonSize.large,
            onPressed: () {
              final w = double.tryParse(weightController.text.replaceAll(',', '.'));
              if (w == null) return;
              ref.read(weightListProvider.notifier).add(
                    weightKg: w,
                    waistCm: double.tryParse(waistController.text.replaceAll(',', '.')),
                    muscleRatePercent: double.tryParse(muscleController.text.replaceAll(',', '.')),
                    fatRatePercent: double.tryParse(fatController.text.replaceAll(',', '.')),
                  );
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}
