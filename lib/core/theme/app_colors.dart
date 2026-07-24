import 'package:flutter/material.dart';

/// Tek kaynak renk sistemi. Hiçbir widget doğrudan Color(0x...) kullanmamalı,
/// bunun yerine AppColors üzerinden erişmelidir.
///
/// Palet (Stitch "Wellness Intelligence System" referansı): saf beyaz zemin
/// üzerinde doygun Royal Blue ana vurgu. Semantik aksanlar: kalori=mercan,
/// protein=yeşil, karbonhidrat=mavi, yağ=amber. Marka rengi (mavi) hem açık
/// hem koyu temada aynı; sadece nötrler (zemin/yüzey) temaya göre değişir.
class AppColors {
  AppColors._();

  // Brand — Royal Blue
  static const Color primary = Color(0xFF0B5FD6); // CTA, aktif durum, marka
  static const Color primaryDark = Color(0xFF0A4CAB);
  static const Color primaryBright = Color(0xFF0070EB);
  static const Color secondary = Color(0xFF0A3D8F); // koyu "hero" kart anchor'ı (deep blue)
  static const Color secondaryLight = Color(0xFF2563EB);
  static const Color tertiary = Color(0xFFF2A93C); // amber — rozet/ikinci vurgu, yağ

  // İkon rozeti arka planı (soft-tonlu daire)
  static const Color iconTintLight = Color(0xFFDCE9FF); // açık tema: soft mavi
  static const Color iconTintDark = Color(0xFF1B2A45); // koyu tema: koyu mavi

  // Gradients (yalnızca vurgu amaçlı: hero kart, ring)
  static const List<Color> heroGradient = [Color(0xFF0A3D8F), Color(0xFF0B5FD6)];
  static const List<Color> energyGradient = [Color(0xFFFF6A4D), Color(0xFFFF8A5B)];
  static const List<Color> waterGradient = [Color(0xFF0B5FD6), Color(0xFF4DA3FF)];
  static const List<Color> successGradient = [Color(0xFF22C55E), Color(0xFF0B5FD6)];

  // Light theme neutrals (referans: beyaz kartlar + çok açık mavi zemin)
  static const Color lightBg = Color(0xFFF8F9FF);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFEFF4FF);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightTextPrimary = Color(0xFF0B1C30);
  static const Color lightTextSecondary = Color(0xFF414755);
  static const Color lightTextTertiary = Color(0xFF717786);

  // Dark theme neutrals (Faz 4'ten korunur — koyu tema karakteri değişmez)
  static const Color darkBg = Color(0xFF0B0D17);
  static const Color darkSurface = Color(0xFF14162A);
  static const Color darkSurfaceAlt = Color(0xFF1C1F35);
  static const Color darkBorder = Color(0xFF2A2D45);
  static const Color darkTextPrimary = Color(0xFFF3F4FA);
  static const Color darkTextSecondary = Color(0xFFA6A9C4);
  static const Color darkTextTertiary = Color(0xFF6B6F8C);

  // Semantic
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF2A93C);
  static const Color error = Color(0xFFE5484D);
  static const Color info = Color(0xFF0B5FD6);
  static const Color calorie = Color(0xFFFF6A4D); // kalori/enerji — mercan

  // Macro colors (beslenme grafikleri, referans paletine göre)
  static const Color macroProtein = Color(0xFF16A34A); // yeşil
  static const Color macroCarb = Color(0xFF2563EB); // mavi
  static const Color macroFat = Color(0xFFF2A93C); // amber
  static const Color macroFiber = Color(0xFF0EA5A4); // teal
}
