import 'package:flutter/material.dart';

/// Tek kaynak renk sistemi. Hiçbir widget doğrudan Color(0x...) kullanmamalı,
/// bunun yerine AppColors üzerinden erişmelidir.
///
/// Palet ailesi: orman yeşili (koyu, kurumsal anchor — kartlar, ikon vurguları),
/// yumuşak adaçayı (açık yeşil — ikon arka planları), enerjik mercan (CTA'lar,
/// ilerleme çubukları, öne çıkan kartlar), sıcak amber (rozet/ikinci vurgu).
class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFFFF6F59); // enerjik mercan — CTA/ilerleme
  static const Color primaryDark = Color(0xFFE5573F);
  static const Color secondary = Color(0xFF1B4332); // orman yeşili — anchor/kart
  static const Color secondaryLight = Color(0xFF2D6A4F);
  static const Color tertiary = Color(0xFFF2A93C); // sıcak amber — rozet
  static const Color sage = Color(0xFFCFE8D8); // yumuşak adaçayı — ikon arka planı (açık tema)
  static const Color sageDark = Color(0xFF24402F); // adaçayı — ikon arka planı (koyu tema)
  static const Color sageAccent = Color(0xFF8FC9AD); // orta ton adaçayı — gradient ara rengi

  // Gradients (yalnızca vurgu amaçlı kullanılır: hero kart, ring, öne çıkan kart)
  static const List<Color> heroGradient = [Color(0xFF1B4332), Color(0xFF2D6A4F)];
  static const List<Color> energyGradient = [Color(0xFFFF6F59), Color(0xFFF2A93C)];
  static const List<Color> waterGradient = [Color(0xFF2D6A4F), Color(0xFF8FC9AD)];
  static const List<Color> successGradient = [Color(0xFF34D399), Color(0xFF2D6A4F)];

  // Light theme neutrals
  static const Color lightBg = Color(0xFFF6F7FB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFEFF1F8);
  static const Color lightBorder = Color(0xFFE6E8F0);
  static const Color lightTextPrimary = Color(0xFF14162B);
  static const Color lightTextSecondary = Color(0xFF6B6F8C);
  static const Color lightTextTertiary = Color(0xFFA0A3BD);

  // Dark theme neutrals
  static const Color darkBg = Color(0xFF0B0D17);
  static const Color darkSurface = Color(0xFF14162A);
  static const Color darkSurfaceAlt = Color(0xFF1C1F35);
  static const Color darkBorder = Color(0xFF2A2D45);
  static const Color darkTextPrimary = Color(0xFFF3F4FA);
  static const Color darkTextSecondary = Color(0xFFA6A9C4);
  static const Color darkTextTertiary = Color(0xFF6B6F8C);

  // Semantic
  static const Color success = Color(0xFF34D399);
  static const Color warning = Color(0xFFFBBF24);
  static const Color error = Color(0xFFF87171);
  static const Color info = Color(0xFF60A5FA);

  // Macro colors (beslenme grafikleri için sabit palet, marka ailesiyle uyumlu)
  static const Color macroProtein = Color(0xFFFF6F59);
  static const Color macroCarb = Color(0xFFF2A93C);
  static const Color macroFat = Color(0xFFD64550);
  static const Color macroFiber = Color(0xFF2D6A4F);
}
