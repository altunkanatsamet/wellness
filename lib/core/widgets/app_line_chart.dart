import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/app_tokens.dart';

/// Uygulama genelinde kullanılan tek çizgi-grafik stili: hafif yatay
/// referans çizgileri ve kartın üstünde isteğe bağlı aralık bilgisi.
class AppLineChart extends StatelessWidget {
  final List<double> values;
  final Color color;
  final double height;
  final String? rangeLabel;

  const AppLineChart({
    super.key,
    required this.values,
    required this.color,
    this.height = 200,
    this.rangeLabel,
  });

  @override
  Widget build(BuildContext context) {
    final minV = values.reduce(math.min);
    final maxV = values.reduce(math.max);
    final pad = (maxV - minV) * 0.15;
    final lo = minV - (pad == 0 ? 1 : pad);
    final hi = maxV + (pad == 0 ? 1 : pad);
    final gridColor = context.colors.border.withValues(alpha: 0.6);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (rangeLabel != null) ...[
          Text(rangeLabel!, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: AppSpacing.sm),
        ],
        SizedBox(
          height: height,
          child: LineChart(
            LineChartData(
              minY: lo,
              maxY: hi,
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: (hi - lo) / 4,
                getDrawingHorizontalLine: (v) => FlLine(color: gridColor, strokeWidth: 1),
              ),
              borderData: FlBorderData(show: false),
              titlesData: const FlTitlesData(
                leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: [for (var i = 0; i < values.length; i++) FlSpot(i.toDouble(), values[i])],
                  isCurved: true,
                  color: color,
                  barWidth: 3,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(show: true, color: color.withValues(alpha: 0.1)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
