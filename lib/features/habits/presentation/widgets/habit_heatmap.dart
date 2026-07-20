import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/date_utils.dart';

/// Basit ısı haritası: son N günün tamamlanma durumunu gösterir (GitHub-vari).
class HabitHeatmap extends StatelessWidget {
  final bool Function(DateTime day) isDone;
  final int weeks;

  const HabitHeatmap({super.key, required this.isDone, this.weeks = 12});

  @override
  Widget build(BuildContext context) {
    final totalDays = weeks * 7;
    final days = AppDateUtils.lastNDays(totalDays);
    // Haftalara böl (7'şerli sütun)
    final columns = <List<DateTime>>[];
    for (var i = 0; i < days.length; i += 7) {
      columns.add(days.sublist(i, (i + 7).clamp(0, days.length)));
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      reverse: true,
      child: Row(
        children: columns.map((col) {
          return Padding(
            padding: const EdgeInsets.only(right: AppSpacing.xs),
            child: Column(
              children: col.map((d) {
                final done = isDone(d);
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: done ? AppColors.success : context.colors.surfaceAlt,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                );
              }).toList(),
            ),
          );
        }).toList(),
      ),
    );
  }
}
