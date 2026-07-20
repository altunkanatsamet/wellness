import 'package:flutter/material.dart';
import '../../../../core/theme/app_tokens.dart';

class MacroBar extends StatelessWidget {
  final String label;
  final double value;
  final double goal;
  final Color color;

  const MacroBar({super.key, required this.label, required this.value, required this.goal, required this.color});

  @override
  Widget build(BuildContext context) {
    final ratio = goal == 0 ? 0.0 : (value / goal).clamp(0, 1).toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: Theme.of(context).textTheme.labelMedium),
            Text('${value.round()} / ${goal.round()}g', style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        ClipRRect(
          borderRadius: AppRadius.pillR,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: ratio),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, val, _) => LinearProgressIndicator(
              value: val,
              minHeight: 8,
              backgroundColor: context.colors.surfaceAlt,
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
        ),
      ],
    );
  }
}
