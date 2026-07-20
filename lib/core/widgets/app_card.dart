import 'package:flutter/material.dart';
import '../theme/app_tokens.dart';

/// Uygulama genelinde kullanılan tek kart sistemi.
/// [glass]: true olduğunda hafif cam efekti (yalnızca gerekli yerlerde kullanılmalı).
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Gradient? gradient;
  final bool elevated;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.xl),
    this.onTap,
    this.color,
    this.gradient,
    this.elevated = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final content = AnimatedContainer(
      duration: AppDurations.fast,
      curve: AppDurations.curve,
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? theme.cardColor) : null,
        gradient: gradient,
        borderRadius: AppRadius.lgR,
        border: gradient == null ? Border.all(color: context.colors.border, width: 1) : null,
        boxShadow: elevated ? AppShadows.elevated(theme.brightness) : AppShadows.soft(theme.brightness),
      ),
      child: child,
    );

    if (onTap == null) return content;

    return Material(
      color: Colors.transparent,
      borderRadius: AppRadius.lgR,
      child: InkWell(
        borderRadius: AppRadius.lgR,
        onTap: onTap,
        child: content,
      ),
    );
  }
}
