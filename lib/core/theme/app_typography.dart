import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Büyük, güçlü görsel hiyerarşiye sahip tipografi sistemi.
/// Manrope: başlıklar ve sayılar (geometrik, kendinden emin, 700-800 ağırlık).
/// Inter: gövde metni ve etiketler (nötr, okunur).
class AppTypography {
  AppTypography._();

  static TextTheme textTheme(Color primary, Color secondary) {
    TextStyle heading({required double fontSize, required FontWeight fontWeight, double? letterSpacing, double? height, required Color color}) {
      return GoogleFonts.manrope(fontSize: fontSize, fontWeight: fontWeight, letterSpacing: letterSpacing, height: height, color: color);
    }

    TextStyle body({required double fontSize, required FontWeight fontWeight, double? letterSpacing, double? height, required Color color}) {
      return GoogleFonts.inter(fontSize: fontSize, fontWeight: fontWeight, letterSpacing: letterSpacing, height: height, color: color);
    }

    return TextTheme(
      // Display - Ana sayfa hero rakamları (kalori, streak vb.) — Manrope
      displayLarge: heading(fontSize: 48, fontWeight: FontWeight.w800, letterSpacing: -1.2, height: 1.05, color: primary),
      displayMedium: heading(fontSize: 36, fontWeight: FontWeight.w800, letterSpacing: -0.8, height: 1.1, color: primary),
      displaySmall: heading(fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: -0.5, height: 1.15, color: primary),

      // Headline - Sayfa başlıkları — Manrope
      headlineLarge: heading(fontSize: 26, fontWeight: FontWeight.w700, letterSpacing: -0.4, color: primary),
      headlineMedium: heading(fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.3, color: primary),
      headlineSmall: heading(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.2, color: primary),

      // Title - Kart başlıkları — Manrope
      titleLarge: heading(fontSize: 17, fontWeight: FontWeight.w700, color: primary),
      titleMedium: heading(fontSize: 15, fontWeight: FontWeight.w600, color: primary),
      titleSmall: heading(fontSize: 13, fontWeight: FontWeight.w600, color: secondary),

      // Body — Inter
      bodyLarge: body(fontSize: 16, fontWeight: FontWeight.w400, height: 1.4, color: primary),
      bodyMedium: body(fontSize: 14, fontWeight: FontWeight.w400, height: 1.4, color: primary),
      bodySmall: body(fontSize: 12, fontWeight: FontWeight.w400, height: 1.3, color: secondary),

      // Label — Inter
      labelLarge: body(fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.1, color: primary),
      labelMedium: body(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.2, color: secondary),
      labelSmall: body(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.3, color: secondary),
    );
  }
}
