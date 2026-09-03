import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../domain/models/sleep_night.dart';
import '../../domain/models/sleep_schedule.dart';
import '../../domain/services/trend_calculator.dart';

/// One point per night, hours on the vertical axis.
///
/// Nights with no record are plotted as [FlSpot.nullSpot], which breaks the
/// line. Plotting a missing night at zero hours would be a lie that distorts
/// both the shape of the trend and every average drawn from it.
class SleepChart extends StatelessWidget {
  const SleepChart({
    super.key,
    required this.nights,
    required this.schedule,
    required this.today,
  });

  final List<SleepNight?> nights;
  final SleepSchedule schedule;
  final DateTime today;

  static const _trend = TrendCalculator();

  @override
  Widget build(BuildContext context) {
    final goalHours = schedule.goal.inMinutes / 60.0;
    final recorded =
        nights.whereType<SleepNight>().map((n) => n.hours!).toList();

    // Whole-hour bounds keep the gridlines and labels on round numbers.
    final lo = recorded.isEmpty
        ? goalHours - 2
        : math.min(recorded.reduce(math.min), goalHours);
    final hi = recorded.isEmpty
        ? goalHours + 2
        : math.max(recorded.reduce(math.max), goalHours);
    final minY = math.max(0.0, (lo - 0.8).floorToDouble());
    final maxY = (hi + 0.8).ceilToDouble();
    final yInterval = _yInterval(minY, maxY);

    // A little horizontal breathing room so the first and last dots are not
    // sliced in half by the plot edge.
    const xPad = 0.4;

    final average = _trend.movingAverageHours(nights);

    return LineChart(
      LineChartData(
        minX: -xPad,
        maxX: (nights.length - 1) + xPad,
        minY: minY,
        maxY: maxY,
        clipData: const FlClipData.all(),
        gridData: FlGridData(
          drawVerticalLine: false,
          horizontalInterval: yInterval,
          getDrawingHorizontalLine: (_) => FlLine(
            color: AppColors.outline.withValues(alpha: 0.45),
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 34,
              interval: yInterval,
              getTitlesWidget: (value, meta) {
                // fl_chart emits a label at each axis extreme in addition to
                // the interval sequence, which double-prints the top and
                // bottom values. Dropping the extremes leaves one clean label
                // per gridline.
                if (value <= meta.min + 0.01 || value >= meta.max - 0.01) {
                  return const SizedBox.shrink();
                }
                return SideTitleWidget(
                  meta: meta,
                  child: Text(
                    '${value.round()}h',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textTertiary,
                    ),
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 26,
              interval: 1,
              getTitlesWidget: (value, meta) => _bottomTitle(value, meta),
            ),
          ),
        ),
        // The goal is the line everything else is read against, so it is drawn
        // as a reference rather than left to the viewer's imagination.
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            HorizontalLine(
              y: goalHours,
              color: AppColors.onTrack.withValues(alpha: 0.55),
              strokeWidth: 1.5,
              dashArray: const [6, 5],
              label: HorizontalLineLabel(
                show: true,
                alignment: Alignment.topRight,
                padding: const EdgeInsets.only(right: 4, bottom: 4),
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onTrack,
                ),
                labelResolver: (_) => 'GOAL',
              ),
            ),
          ],
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => AppColors.surfaceHigh,
            tooltipBorderRadius: BorderRadius.circular(10),
            tooltipBorder: const BorderSide(color: AppColors.outline),
            getTooltipItems: _tooltipItems,
          ),
          getTouchedSpotIndicator: (bar, indexes) => indexes
              .map(
                (_) => TouchedSpotIndicatorData(
                  FlLine(color: AppColors.accent.withValues(alpha: 0.5), strokeWidth: 1),
                  FlDotData(
                    getDotPainter: (spot, _, _, _) => FlDotCirclePainter(
                      radius: 5,
                      color: AppColors.accent,
                      strokeWidth: 2,
                      strokeColor: AppColors.backgroundBottom,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        lineBarsData: [
          // Smoothed trend behind the nightly points.
          LineChartBarData(
            spots: [
              for (var i = 0; i < average.length; i++)
                if (average[i] == null)
                  FlSpot.nullSpot
                else
                  FlSpot(i.toDouble(), average[i]!),
            ],
            isCurved: true,
            curveSmoothness: 0.28,
            color: AppColors.accentSoft.withValues(alpha: 0.85),
            barWidth: 2,
            dashArray: const [5, 4],
            dotData: const FlDotData(show: false),
          ),
          // The nightly hours themselves.
          LineChartBarData(
            spots: [
              for (var i = 0; i < nights.length; i++)
                if (nights[i]?.hours == null)
                  FlSpot.nullSpot
                else
                  FlSpot(i.toDouble(), nights[i]!.hours!),
            ],
            isCurved: true,
            curveSmoothness: 0.22,
            preventCurveOverShooting: true,
            color: AppColors.accent,
            barWidth: 3,
            isStrokeCapRound: true,
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.accent.withValues(alpha: 0.28),
                  AppColors.accent.withValues(alpha: 0.0),
                ],
              ),
            ),
            dotData: FlDotData(
              getDotPainter: (spot, _, _, _) => FlDotCirclePainter(
                radius: 3.5,
                // Points are tinted by how the night scored, so the shape and
                // the quality of the trend read at the same glance.
                color: _dotColour(spot.y, goalHours),
                strokeWidth: 2,
                strokeColor: AppColors.backgroundBottom,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _dotColour(double hours, double goalHours) {
    final deficit = goalHours - hours;
    if (deficit <= 0.25) return AppColors.onTrack;
    if (deficit <= 1) return AppColors.close;
    if (deficit <= 2) return AppColors.drifting;
    return AppColors.offTrack;
  }

  double _yInterval(double minY, double maxY) {
    final span = maxY - minY;
    if (span <= 5) return 1;
    if (span <= 10) return 2;
    return 3;
  }

  Widget _bottomTitle(double value, TitleMeta meta) {
    // The padded axis ends are not real nights; without this they round to the
    // first and last index and print those labels a second time.
    if ((value - value.roundToDouble()).abs() > 0.01) {
      return const SizedBox.shrink();
    }

    final index = value.round();
    if (index < 0 || index >= nights.length) return const SizedBox.shrink();

    // Label roughly five points regardless of window size.
    final step = math.max(1, (nights.length / 5).round());
    if (index % step != 0 && index != nights.length - 1) {
      return const SizedBox.shrink();
    }

    final date = today.subtract(Duration(days: nights.length - 1 - index));
    const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return SideTitleWidget(
      meta: meta,
      space: 4,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            labels[date.weekday - 1],
            style: const TextStyle(
              fontSize: 10,
              height: 1.1,
              fontWeight: FontWeight.w700,
              color: AppColors.textTertiary,
            ),
          ),
          Text(
            '${date.day}',
            style: const TextStyle(
              fontSize: 9,
              height: 1.1,
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }

  List<LineTooltipItem?> _tooltipItems(List<LineBarSpot> spots) {
    return spots.map((spot) {
      // Only annotate the nightly series; the smoothed line has no tooltip.
      if (spot.barIndex == 0) return null;

      final index = spot.x.round();
      final night = index >= 0 && index < nights.length ? nights[index] : null;
      if (night == null) return null;

      final hours = night.duration!.inHours;
      final minutes = night.duration!.inMinutes % 60;
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ];

      return LineTooltipItem(
        '${hours}h ${minutes}m\n',
        const TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
        children: [
          TextSpan(
            text: '${months[night.nightOf.month - 1]} ${night.nightOf.day}',
            style: const TextStyle(
              color: AppColors.textTertiary,
              fontWeight: FontWeight.w500,
              fontSize: 11,
            ),
          ),
        ],
      );
    }).toList();
  }
}
