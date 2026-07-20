import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/app_tokens.dart';

/// Uygulama genelinde kullanılan tek bar-grafik stili: aralıklara ekran
/// genişliğine göre orantılı barlar, hafif yatay referans çizgileri, hedefi
/// karşılayan/karşılamayan günler için farklı renk ve isteğe bağlı kesikli
/// hedef çizgisi.
class AppBarChart extends StatelessWidget {
  final List<String> labels;
  final List<double> values;
  final Color color;
  final Color? belowTargetColor;
  final double? target;
  final double height;
  final String? rangeLabel;

  const AppBarChart({
    super.key,
    required this.labels,
    required this.values,
    required this.color,
    this.belowTargetColor,
    this.target,
    this.height = 200,
    this.rangeLabel,
  }) : assert(labels.length == values.length);

  @override
  Widget build(BuildContext context) {
    final maxValue = values.isEmpty ? 0.0 : values.reduce(math.max);
    final ceiling = math.max(maxValue, target ?? 0);
    final chartMax = ceiling <= 0 ? 1.0 : ceiling * 1.25;
    final belowColor = belowTargetColor ?? color.withValues(alpha: 0.28);
    final gridColor = context.colors.border.withValues(alpha: 0.6);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (rangeLabel != null) ...[
          Text(rangeLabel!, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: AppSpacing.sm),
        ],
        LayoutBuilder(
          builder: (context, constraints) {
            final count = values.isEmpty ? 1 : values.length;
            final slot = constraints.maxWidth / count;
            final barWidth = (slot * 0.42).clamp(8.0, 26.0);

            return SizedBox(
              height: height,
              child: BarChart(
                BarChartData(
                  maxY: chartMax,
                  minY: 0,
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: chartMax / 4,
                    getDrawingHorizontalLine: (v) => FlLine(color: gridColor, strokeWidth: 1),
                  ),
                  borderData: FlBorderData(show: false),
                  extraLinesData: target == null
                      ? const ExtraLinesData()
                      : ExtraLinesData(horizontalLines: [
                          HorizontalLine(
                            y: target!,
                            color: context.colors.textTertiary,
                            strokeWidth: 1,
                            dashArray: const [6, 4],
                          ),
                        ]),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final i = value.toInt();
                          if (i < 0 || i >= labels.length) return const SizedBox.shrink();
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(labels[i], style: Theme.of(context).textTheme.bodySmall),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: List.generate(values.length, (i) {
                    final v = values[i];
                    final met = target == null || v >= target!;
                    return BarChartGroupData(x: i, barRods: [
                      BarChartRodData(toY: v, width: barWidth, color: met ? color : belowColor, borderRadius: AppRadius.smR),
                    ]);
                  }),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
