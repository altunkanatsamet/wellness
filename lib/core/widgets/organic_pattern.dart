import 'package:flutter/material.dart';

/// Koyu "hero" kartların arkasına yerleştirilen organik, birbirine binen daire
/// deseni. Sert köşeli, veri-yoğun görünümü yumuşatmak için kullanılır.
/// Kullanım: bir [Stack]'in ilk çocuğu olarak, üstüne asıl içerik gelecek
/// şekilde yerleştirilir.
class OrganicPattern extends StatelessWidget {
  final Color color;
  final BorderRadius borderRadius;

  const OrganicPattern({
    super.key,
    required this.color,
    required this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Stack(
          children: [
            Positioned(top: -70, right: -50, child: _blob(200, color.withValues(alpha: 0.12))),
            Positioned(bottom: -90, left: -70, child: _blob(240, color.withValues(alpha: 0.08))),
            Positioned(top: 30, right: 50, child: _blob(64, color.withValues(alpha: 0.16))),
          ],
        ),
      ),
    );
  }

  Widget _blob(double size, Color c) {
    return Container(width: size, height: size, decoration: BoxDecoration(color: c, shape: BoxShape.circle));
  }
}
