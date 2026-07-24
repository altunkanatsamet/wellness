import 'package:flutter/material.dart';
import '../theme/app_tokens.dart';

/// Bir ikonu renkli/soft-tonlu bir dairenin (veya yuvarlak karenin) içinde
/// gösteren küçük, tekrar kullanılabilir rozet. Öncelik seviyeleri, alışkanlık
/// ikonları, besin sonuçları gibi her yerde tutarlı ikon sunumu için.
///
/// - [filled] false: soft tonlu arka plan + renkli ikon (varsayılan).
/// - [filled] true : dolu renk arka plan + beyaz ikon (aktif/tamamlanmış durum).
class IconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  final double? iconSize;
  final bool filled;
  final bool square;

  const IconBadge({
    super.key,
    required this.icon,
    required this.color,
    this.size = 44,
    this.iconSize,
    this.filled = false,
    this.square = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: filled ? color : color.withValues(alpha: 0.12),
        shape: square ? BoxShape.rectangle : BoxShape.circle,
        borderRadius: square ? AppRadius.mdR : null,
      ),
      child: Icon(icon, size: iconSize ?? size * 0.45, color: filled ? Colors.white : color),
    );
  }
}
