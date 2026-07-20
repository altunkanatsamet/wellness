import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// Uygulama genelinde kullanılan tek sekme/görünüm anahtarı stili
/// (ör. Planlayıcı'da Gün/Hafta/Ay, AI Asistan'da Öneriler/Sohbet).
class AppSegmentedControl<T> extends StatelessWidget {
  final T value;
  final List<T> options;
  final String Function(T) labelBuilder;
  final ValueChanged<T> onChanged;

  const AppSegmentedControl({
    super.key,
    required this.value,
    required this.options,
    required this.labelBuilder,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(color: context.colors.surfaceAlt, borderRadius: AppRadius.pillR),
      child: Row(
        children: options.map((o) {
          final selected = o == value;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(o),
              child: AnimatedContainer(
                duration: AppDurations.fast,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                decoration: BoxDecoration(
                  color: selected ? Theme.of(context).cardColor : Colors.transparent,
                  borderRadius: AppRadius.pillR,
                  boxShadow: selected ? AppShadows.soft(Theme.of(context).brightness) : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  labelBuilder(o),
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: selected ? AppColors.primary : context.colors.textSecondary,
                      ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
