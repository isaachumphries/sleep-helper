import 'dart:math' as math;

import '../models/sleep_night.dart';
import '../models/sleep_schedule.dart';
import '../models/trend.dart';
import 'adherence_calculator.dart';

/// Aggregates recent nights into the numbers shown on the trends screen.
class TrendCalculator {
  const TrendCalculator({
    this.adherence = const AdherenceCalculator(),
  });

  final AdherenceCalculator adherence;

  /// Sleep debt is clamped to this either way, so a rough stretch stays a
  /// recoverable number rather than a spiral.
  static const Duration debtLimit = Duration(hours: 20);

  /// [nights] may contain gaps and unresolved entries; both are skipped rather
  /// than treated as zero-hour nights.
  SleepTrend summarise(
    List<SleepNight> nights,
    SleepSchedule schedule, {
    int windowSize = 7,
  }) {
    final recent = _mostRecent(nights, windowSize);
    final complete = recent.where((n) => n.isComplete).toList();
    if (complete.isEmpty) return const SleepTrend.empty();

    final totalMinutes = complete.fold<int>(
      0,
      (sum, n) => sum + n.duration!.inMinutes,
    );
    final average = Duration(minutes: totalMinutes ~/ complete.length);

    final debtMinutes = complete.fold<int>(
      0,
      (sum, n) => sum + (n.duration! - schedule.goal).inMinutes,
    );
    final debt = Duration(
      minutes: debtMinutes.clamp(-debtLimit.inMinutes, debtLimit.inMinutes),
    );

    final scores = complete
        .map((n) => adherence.evaluate(n, schedule)?.score)
        .whereType<double>()
        .toList();
    final averageScore = scores.isEmpty
        ? null
        : scores.reduce((a, b) => a + b) / scores.length;

    return SleepTrend(
      recordedNights: complete.length,
      windowSize: windowSize,
      averageDuration: average,
      sleepDebt: debt,
      averageScore: averageScore,
      regularity: regularityMinutes(complete),
    );
  }

  /// Standard deviation of the sleep midpoint across [nights].
  ///
  /// Midpoints are expressed as minutes since the previous noon so that times
  /// either side of midnight stay on a continuous scale.
  double? regularityMinutes(List<SleepNight> nights) {
    final midpoints = <double>[];
    for (final night in nights) {
      final start = night.asleepAt;
      final duration = night.duration;
      if (start == null || duration == null) continue;
      final mid = start.add(duration ~/ 2);
      final minutesSinceMidnight = mid.hour * 60 + mid.minute;
      midpoints.add(
        (minutesSinceMidnight < 720
                ? minutesSinceMidnight + 720
                : minutesSinceMidnight - 720)
            .toDouble(),
      );
    }
    if (midpoints.length < 2) return null;

    final mean = midpoints.reduce((a, b) => a + b) / midpoints.length;
    final variance = midpoints
            .map((m) => math.pow(m - mean, 2).toDouble())
            .reduce((a, b) => a + b) /
        midpoints.length;
    return math.sqrt(variance);
  }

  /// Trailing average used for the smoothed line on the chart. Entries are null
  /// wherever there is not enough data, so the line breaks instead of lying.
  List<double?> movingAverageHours(List<SleepNight?> nights, {int window = 7}) {
    final result = <double?>[];
    for (var i = 0; i < nights.length; i++) {
      final slice = nights
          .sublist(math.max(0, i - window + 1), i + 1)
          .whereType<SleepNight>()
          .map((n) => n.hours)
          .whereType<double>()
          .toList();
      result.add(
        slice.length < 2 ? null : slice.reduce((a, b) => a + b) / slice.length,
      );
    }
    return result;
  }

  List<SleepNight> _mostRecent(List<SleepNight> nights, int count) {
    final sorted = [...nights]..sort((a, b) => b.nightOf.compareTo(a.nightOf));
    return sorted.take(count).toList();
  }
}
