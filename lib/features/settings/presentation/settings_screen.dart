import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_input.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_button.dart';
import '../../../shared/providers/app_strings.dart';
import '../../../shared/providers/app_providers.dart';
import '../../../shared/providers/hive_boxes.dart';
import '../../profile/presentation/providers/profile_providers.dart';
import '../../nutrition/presentation/providers/nutrition_providers.dart';
import '../../water/presentation/providers/water_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final name = ref.watch(profileNameProvider);

    return Scaffold(
      appBar: AppBar(title: Text(s.settings)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.huge),
        children: [
          _sectionCard(context, s.profile, [
            _tile(context, Icons.person_outline_rounded, 'İsim', trailing: name, onTap: () => _editNameSheet(context, ref, name)),
            _tile(context, Icons.height_rounded, 'Boy (cm)', trailing: '${ref.watch(profileRepositoryProvider).heightCm.round()}', onTap: () => _editHeightSheet(context, ref)),
          ]),
          const SizedBox(height: AppSpacing.xl),
          _sectionCard(context, s.theme, [
            _radioTile(context, 'Sistem', themeMode == ThemeMode.system, () => ref.read(themeModeProvider.notifier).set(ThemeMode.system)),
            _radioTile(context, 'Açık', themeMode == ThemeMode.light, () => ref.read(themeModeProvider.notifier).set(ThemeMode.light)),
            _radioTile(context, 'Koyu', themeMode == ThemeMode.dark, () => ref.read(themeModeProvider.notifier).set(ThemeMode.dark)),
          ]),
          const SizedBox(height: AppSpacing.xl),
          _sectionCard(context, s.language, [
            _radioTile(context, 'Türkçe', locale == 'tr', () => ref.read(localeProvider.notifier).set('tr')),
            _radioTile(context, 'English', locale == 'en', () => ref.read(localeProvider.notifier).set('en')),
          ]),
          const SizedBox(height: AppSpacing.xl),
          _sectionCard(context, 'Hedefler', [
            _tile(context, Icons.local_fire_department_outlined, 'Kalori Hedefi', trailing: '${ref.watch(nutritionRepositoryProvider).calorieGoal.round()} kcal', onTap: () => _editCalorieGoalSheet(context, ref)),
            _tile(context, Icons.water_drop_outlined, 'Su Hedefi', trailing: '${ref.watch(waterGoalProvider)} ml', onTap: () => _editWaterGoalSheet(context, ref)),
          ]),
          const SizedBox(height: AppSpacing.xl),
          _sectionCard(context, s.notifications, [
            _switchTile(context, 'taskRemindersEnabled', 'Görev hatırlatmaları'),
            _switchTile(context, 'waterRemindersEnabled', 'Su hatırlatmaları'),
          ]),
          const SizedBox(height: AppSpacing.xl),
          _sectionCard(context, null, [
            _tile(context, Icons.backup_outlined, s.backup, onTap: () => _showComingSoon(context, s.backup)),
            _tile(context, Icons.privacy_tip_outlined, 'Gizlilik', onTap: () => _showPrivacyDialog(context)),
            _tile(context, Icons.workspace_premium_outlined, s.premium, onTap: () => _showComingSoon(context, s.premium)),
            _tile(context, Icons.info_outline_rounded, s.about, onTap: () => _showAboutDialog(context)),
          ]),
        ],
      ),
    );
  }

  Widget _sectionCard(BuildContext context, String? title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) ...[
          Padding(padding: const EdgeInsets.only(bottom: AppSpacing.sm, left: 4), child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
        ],
        AppCard(padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs), child: Column(children: children)),
      ],
    );
  }

  Widget _tile(BuildContext context, IconData icon, String label, {String? trailing, required VoidCallback onTap}) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: AppColors.primary),
      title: Text(label, style: Theme.of(context).textTheme.bodyLarge),
      trailing: trailing != null
          ? Text(trailing, style: Theme.of(context).textTheme.bodyMedium)
          : Icon(Icons.chevron_right_rounded, color: context.colors.textTertiary),
    );
  }

  Widget _radioTile(BuildContext context, String label, bool selected, VoidCallback onTap) {
    return ListTile(
      onTap: onTap,
      title: Text(label, style: Theme.of(context).textTheme.bodyLarge),
      trailing: Icon(selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, color: selected ? AppColors.primary : context.colors.textTertiary),
    );
  }

  Widget _switchTile(BuildContext context, String settingsKey, String label) {
    final box = Hive.box(HiveBoxes.settings);
    return StatefulBuilder(builder: (context, setState) {
      final value = box.get(settingsKey, defaultValue: true) as bool;
      return SwitchListTile(
        title: Text(label, style: Theme.of(context).textTheme.bodyLarge),
        value: value,
        activeThumbColor: AppColors.primary,
        onChanged: (v) => setState(() => box.put(settingsKey, v)),
      );
    });
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$feature yakında kullanıma sunulacak.')),
    );
  }

  void _showPrivacyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Gizlilik'),
        content: const Text(
          'Verilerin (görevler, beslenme, su, kilo, alışkanlıklar) yalnızca bu cihazda saklanır ve '
          'üçüncü taraflarla paylaşılmaz. Beslenme aramasında ürün bilgisi almak için OpenFoodFacts '
          'servisine istek gönderilir.',
        ),
        actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Tamam'))],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Vitalis',
      applicationVersion: '1.0.0',
      applicationLegalese: '© ${DateTime.now().year} Vitalis',
    );
  }

  void _editNameSheet(BuildContext context, WidgetRef ref, String current) {
    final controller = TextEditingController(text: current);
    AppBottomSheet.show(
      context,
      title: 'İsmini Değiştir',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppInput(controller: controller),
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: 'Kaydet',
            fullWidth: true,
            onPressed: () {
              ref.read(profileNameProvider.notifier).set(controller.text.trim());
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }

  void _editHeightSheet(BuildContext context, WidgetRef ref) {
    final repo = ref.read(profileRepositoryProvider);
    final controller = TextEditingController(text: repo.heightCm.round().toString());
    AppBottomSheet.show(
      context,
      title: 'Boy (cm)',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppInput(controller: controller, keyboardType: TextInputType.number),
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: 'Kaydet',
            fullWidth: true,
            onPressed: () async {
              final v = double.tryParse(controller.text);
              if (v != null) await repo.setHeight(v);
              if (context.mounted) Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }

  void _editCalorieGoalSheet(BuildContext context, WidgetRef ref) {
    final repo = ref.read(nutritionRepositoryProvider);
    final controller = TextEditingController(text: repo.calorieGoal.round().toString());
    AppBottomSheet.show(
      context,
      title: 'Kalori Hedefi',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppInput(controller: controller, keyboardType: TextInputType.number, suffix: const Padding(padding: EdgeInsets.only(right: AppSpacing.md), child: Center(widthFactor: 1, child: Text('kcal')))),
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: 'Kaydet',
            fullWidth: true,
            onPressed: () async {
              final v = double.tryParse(controller.text);
              if (v != null) await repo.setGoals(calorie: v);
              if (context.mounted) Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }

  void _editWaterGoalSheet(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController(text: ref.read(waterGoalProvider).toString());
    AppBottomSheet.show(
      context,
      title: 'Su Hedefi (ml)',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppInput(controller: controller, keyboardType: TextInputType.number),
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: 'Kaydet',
            fullWidth: true,
            onPressed: () async {
              final v = int.tryParse(controller.text);
              if (v != null) await ref.read(waterProvider.notifier).setGoal(v);
              if (context.mounted) Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}
