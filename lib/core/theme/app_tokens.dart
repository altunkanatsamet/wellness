import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Spacing ölçeği: 4px bazlı. Sayfalarda ham sayı yerine bu sabitler kullanılmalı.
class AppSpacing {
  AppSpacing._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double huge = 40;
}

class AppRadius {
  AppRadius._();
  static const double sm = 16;
  static const double md = 20;
  static const double lg = 24;
  static const double xl = 28;
  static const double pill = 999;

  static BorderRadius get smR => BorderRadius.circular(sm);
  static BorderRadius get mdR => BorderRadius.circular(md);
  static BorderRadius get lgR => BorderRadius.circular(lg);
  static BorderRadius get xlR => BorderRadius.circular(xl);
  static BorderRadius get pillR => BorderRadius.circular(pill);
}

class AppShadows {
  AppShadows._();

  // Referans: ultra-diffused, çok hafif gölge (0 10px 30px rgba(0,0,0,0.04)).
  static List<BoxShadow> soft(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return [
      BoxShadow(
        color: isDark ? Colors.black.withValues(alpha: 0.25) : const Color(0xFF0B1C30).withValues(alpha: 0.04),
        blurRadius: 24,
        offset: const Offset(0, 8),
      ),
    ];
  }

  static List<BoxShadow> elevated(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return [
      BoxShadow(
        color: isDark ? Colors.black.withValues(alpha: 0.32) : const Color(0xFF0B1C30).withValues(alpha: 0.06),
        blurRadius: 30,
        offset: const Offset(0, 10),
      ),
    ];
  }

  static List<BoxShadow> glow(Color color) {
    return [
      BoxShadow(color: color.withValues(alpha: 0.35), blurRadius: 24, offset: const Offset(0, 10)),
    ];
  }
}

class AppDurations {
  AppDurations._();
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration base = Duration(milliseconds: 320);
  static const Duration slow = Duration(milliseconds: 500);
  static const Curve curve = Curves.easeOutCubic;
}

/// Uygulamaya özgü gradient/renk token'larına context üzerinden erişim.
class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  final Color surfaceAlt;
  final Color border;
  final Color textSecondary;
  final Color textTertiary;
  final Color iconBg;

  const AppColorsExtension({
    required this.surfaceAlt,
    required this.border,
    required this.textSecondary,
    required this.textTertiary,
    required this.iconBg,
  });

  static const light = AppColorsExtension(
    surfaceAlt: AppColors.lightSurfaceAlt,
    border: AppColors.lightBorder,
    textSecondary: AppColors.lightTextSecondary,
    textTertiary: AppColors.lightTextTertiary,
    iconBg: AppColors.iconTintLight,
  );

  static const dark = AppColorsExtension(
    surfaceAlt: AppColors.darkSurfaceAlt,
    border: AppColors.darkBorder,
    textSecondary: AppColors.darkTextSecondary,
    textTertiary: AppColors.darkTextTertiary,
    iconBg: AppColors.iconTintDark,
  );

  @override
  AppColorsExtension copyWith({Color? surfaceAlt, Color? border, Color? textSecondary, Color? textTertiary, Color? iconBg}) {
    return AppColorsExtension(
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      border: border ?? this.border,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      iconBg: iconBg ?? this.iconBg,
    );
  }

  @override
  AppColorsExtension lerp(ThemeExtension<AppColorsExtension>? other, double t) {
    if (other is! AppColorsExtension) return this;
    return AppColorsExtension(
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      border: Color.lerp(border, other.border, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      iconBg: Color.lerp(iconBg, other.iconBg, t)!,
    );
  }
}

extension BuildContextTheme on BuildContext {
  AppColorsExtension get colors => Theme.of(this).extension<AppColorsExtension>()!;
}
