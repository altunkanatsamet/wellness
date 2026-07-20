import 'package:flutter/material.dart';

/// Sayısal değerlerin (kalori, kilo, su ml) yumuşak geçişle güncellendiği metin.
class AnimatedCounter extends StatelessWidget {
  final double value;
  final TextStyle? style;
  final int decimals;
  final String suffix;

  const AnimatedCounter({
    super.key,
    required this.value,
    this.style,
    this.decimals = 0,
    this.suffix = '',
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, val, _) {
        return Text('${val.toStringAsFixed(decimals)}$suffix', style: style);
      },
    );
  }
}
