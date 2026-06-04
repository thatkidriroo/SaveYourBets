import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class PLChart extends StatelessWidget {
  final List<Map<String, dynamic>> data;

  const PLChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const SizedBox(
        height: 180,
        child: Center(child: Text('No data to chart', style: TextStyle(color: AppTheme.textSecondary))),
      );
    }

    final spots = <FlSpot>[];
    double maxY = 0, minY = 0;
    for (int i = 0; i < data.length; i++) {
      final pl = (data[i]['pl'] as double);
      spots.add(FlSpot(i.toDouble(), pl));
      if (pl > maxY) maxY = pl;
      if (pl < minY) minY = pl;
    }
    final range = (maxY - minY).abs();
    if (range == 0) {
      maxY = 100;
      minY = -100;
    }

    return SizedBox(
      height: 180,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawHorizontalLine: true,
            drawVerticalLine: false,
            horizontalInterval: range / 4,
            getDrawingHorizontalLine: (_) => FlLine(
              color: AppTheme.border.withValues(alpha: 0.3),
              strokeWidth: 1,
            ),
          ),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 22,
                interval: 5,
                getTitlesWidget: (value, meta) {
                  final idx = value.toInt();
                  if (idx < 0 || idx >= data.length) return const Text('');
                  final date = data[idx]['date'] as DateTime;
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '${date.day}/${date.month}',
                      style: const TextStyle(color: AppTheme.textSecondary, fontSize: 9),
                    ),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: (data.length - 1).toDouble(),
          minY: minY * 1.2,
          maxY: maxY * 1.2,
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              preventCurveOverShooting: true,
              color: AppTheme.winGreen,
              barWidth: 2.5,
              isStrokeCapRound: true,
              dotData: FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppTheme.winGreen.withValues(alpha: 0.2),
                    AppTheme.winGreen.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ],
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (touchedSpots) => touchedSpots.map((s) {
                final pl = s.y;
                final sign = pl >= 0 ? '+' : '';
                return LineTooltipItem(
                  '$sign${pl.toStringAsFixed(0)}',
                  TextStyle(
                    color: pl >= 0 ? AppTheme.winGreen : AppTheme.lossRed,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}
