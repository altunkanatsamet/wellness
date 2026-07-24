import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';
import 'app_tokens.dart';
import 'app_typography.dart';

class AppTheme {
  AppTheme._();

  /// Tüm switch'ler (Yeni Görev "Tüm gün", Ayarlar bildirimleri vb.) tek
  /// yerden: aktifken mercan track + beyaz thumb, pasifken nötr yüzey.
  static SwitchThemeData _switchTheme(Color inactiveTrack, Color border) {
    return SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Colors.white : border,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? AppColors.primary : inactiveTrack,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Colors.transparent : border,
      ),
    );
  }

  /// Tüm ChoiceChip/ActionChip'ler (öncelik, tekrar, öğün seçimi, istatistik
  /// sekmeleri, hızlı öneriler) tek yerden: seçiliyken mercanın soft tonu +
  /// mercan border, değilken nötr border.
  static ChipThemeData _chipTheme(TextTheme textTheme, Color surface, Color border, Color textPrimary) {
    return ChipThemeData(
      backgroundColor: surface,
      selectedColor: AppColors.primary.withValues(alpha: 0.14),
      checkmarkColor: AppColors.primary,
      labelStyle: textTheme.labelLarge?.copyWith(color: textPrimary),
      side: WidgetStateBorderSide.resolveWith(
        (s) => BorderSide(color: s.contains(WidgetState.selected) ? AppColors.primary : border),
      ),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.pillR),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
    );
  }

  static ThemeData light() {
    final textTheme = AppTypography.textTheme(AppColors.lightTextPrimary, AppColors.lightTextSecondary);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.lightBg,
      canvasColor: AppColors.lightBg,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        tertiary: AppColors.tertiary,
        surface: AppColors.lightSurface,
        error: AppColors.error,
      ),
      textTheme: textTheme,
      fontFamily: GoogleFonts.inter().fontFamily,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.lightBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.headlineMedium,
        iconTheme: const IconThemeData(color: AppColors.lightTextPrimary),
      ),
      cardColor: AppColors.lightSurface,
      dividerColor: AppColors.lightBorder,
      splashFactory: InkRipple.splashFactory,
      switchTheme: _switchTheme(AppColors.lightSurfaceAlt, AppColors.lightBorder),
      chipTheme: _chipTheme(textTheme, AppColors.lightSurface, AppColors.lightBorder, AppColors.lightTextPrimary),
      extensions: const [AppColorsExtension.light],
    );
  }

  static ThemeData dark() {
    final textTheme = AppTypography.textTheme(AppColors.darkTextPrimary, AppColors.darkTextSecondary);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darkBg,
      canvasColor: AppColors.darkBg,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        tertiary: AppColors.tertiary,
        surface: AppColors.darkSurface,
        error: AppColors.error,
      ),
      textTheme: textTheme,
      fontFamily: GoogleFonts.inter().fontFamily,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.headlineMedium,
        iconTheme: const IconThemeData(color: AppColors.darkTextPrimary),
      ),
      cardColor: AppColors.darkSurface,
      dividerColor: AppColors.darkBorder,
      splashFactory: InkRipple.splashFactory,
      switchTheme: _switchTheme(AppColors.darkSurfaceAlt, AppColors.darkBorder),
      chipTheme: _chipTheme(textTheme, AppColors.darkSurface, AppColors.darkBorder, AppColors.darkTextPrimary),
      extensions: const [AppColorsExtension.dark],
    );
  }
}
