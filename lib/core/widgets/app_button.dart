import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

enum AppButtonVariant { primary, secondary, text, danger }
enum AppButtonSize { medium, large }

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;
  final bool fullWidth;
  final bool loading;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.medium,
    this.icon,
    this.fullWidth = false,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final height = size == AppButtonSize.large ? 56.0 : 48.0;
    final radius = AppRadius.pillR;
    final disabled = onPressed == null || loading;

    Widget child = loading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: variant == AppButtonVariant.primary ? Colors.white : AppColors.primary,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: AppSpacing.sm)],
              Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            ],
          );

    Widget button;
    switch (variant) {
      case AppButtonVariant.primary:
        // NOT: Ink(decoration:) yerine Material(color:) kullanıyoruz — Ink,
        // dekorasyonu en yakın Material atasına boyar; bottom sheet gibi
        // şeffaf Material'lı yüzeylerde buton arka planı görünmez oluyordu.
        button = DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: disabled ? null : AppShadows.glow(AppColors.primary),
          ),
          child: Material(
            color: disabled ? AppColors.lightTextTertiary.withValues(alpha: 0.3) : AppColors.primary,
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              borderRadius: radius,
              onTap: disabled ? null : onPressed,
              child: Container(
                height: height,
                alignment: Alignment.center,
                child: DefaultTextStyle(
                  style: const TextStyle(color: Colors.white),
                  child: IconTheme(data: const IconThemeData(color: Colors.white), child: child),
                ),
              ),
            ),
          ),
        );
        break;
      case AppButtonVariant.secondary:
        button = Material(
          color: context.colors.surfaceAlt,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: disabled ? null : onPressed,
            child: Container(
              height: height,
              alignment: Alignment.center,
              child: DefaultTextStyle(
                style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
                child: IconTheme(data: IconThemeData(color: Theme.of(context).textTheme.bodyLarge?.color), child: child),
              ),
            ),
          ),
        );
        break;
      case AppButtonVariant.danger:
        button = Material(
          color: AppColors.error.withValues(alpha: 0.12),
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: disabled ? null : onPressed,
            child: Container(
              height: height,
              alignment: Alignment.center,
              child: DefaultTextStyle(
                style: const TextStyle(color: AppColors.error),
                child: IconTheme(data: const IconThemeData(color: AppColors.error), child: child),
              ),
            ),
          ),
        );
        break;
      case AppButtonVariant.text:
        button = InkWell(
          borderRadius: radius,
          onTap: disabled ? null : onPressed,
          child: Container(
            height: height,
            alignment: Alignment.center,
            child: DefaultTextStyle(
              style: const TextStyle(color: AppColors.primary),
              child: IconTheme(data: const IconThemeData(color: AppColors.primary), child: child),
            ),
          ),
        );
        break;
    }

    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }
}
