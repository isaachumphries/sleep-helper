import 'dart:math';

import '../../core/date_utils.dart';
import '../models/sleep_night.dart';
import '../models/sleep_schedule.dart';
import '../models/sleep_source.dart';

/// Builds a plausible month of history so the trends screen has something to
/// say before the user has lived with the app for a month.
///
/// The shape is deliberately *not* a clean upward line. Real sleep data
/// improves, then falls apart during a bad week, then recovers, and it always
/// carries a weekend rhythm. A demo that only ever improves makes the trend
/// screen look like it cannot detect a problem, which is the one thing it
/// exists to do.
class SampleDataGenerator {
  const SampleDataGenerator();

  /// Fixed seed so the same history appears every time.
  static const int seed = 20260902;

  /// Nights offset back from today that are left unrecorded, so the chart's
  /// gap handling is visible rather than theoretical. 17 and 18 are adjacent:
  /// a whole weekend of forgetting to log looks different from four isolated
  /// misses, and both happen.
  static const Set<int> _skippedNights = {3, 11, 17, 18};

  /// How the month reads, oldest to newest: nine rough nights, a fortnight of
  /// steady improvement, a bad week, then a recovery. Each anchor is
  /// `(days from the oldest night, minutes short of goal, minutes past
  /// bedtime)`, linearly interpolated in between.
  static const List<(int, double, double)> _arc = [
    (0, 125, 100), // struggling: late and badly short
    (9, 70, 55),
    (17, 20, 18), // the habit has taken hold
    (20, 85, 70), // a deadline week undoes it
    (23, 115, 95), // worst of it
    (26, 30, 25), // climbing back
    (29, 8, 10), // last few nights are on plan
  ];

  List<SleepNight> generate({
    required DateTime today,
    required SleepSchedule schedule,
    int nights = 30,
  }) {
    final random = Random(seed);
    final results = <SleepNight>[];

    for (var offset = nights - 1; offset >= 0; offset--) {
      if (_skippedNights.contains(offset)) continue;

      final nightOf = dateOnly(today).subtract(Duration(days: offset));
      final daysIn = nights - 1 - offset;
      final (shortfall, drift) = _arcAt(daysIn, nights);

      // How unsettled this stretch is. Bad weeks are not just shorter, they
      // are less predictable, and the regularity metric should show that.
      final instability = (shortfall / 110).clamp(0.25, 1.2);

      // Waking on a Saturday or Sunday means the night before was a Friday or
      // Saturday. People go to bed later and sleep in: social jetlag is the
      // single most recognisable feature of real sleep data.
      final isWeekend = nightOf.weekday == DateTime.saturday ||
          nightOf.weekday == DateTime.sunday;

      final jitter = (random.nextDouble() - 0.5) * 2 * (20 + 45 * instability);
      var bedtimeOffset = (drift + jitter + (isWeekend ? 58 : 0)).round();

      final durationJitter = (random.nextDouble() - 0.5) * 2 * (18 + 22 * instability);
      var minutes = schedule.goal.inMinutes -
          shortfall.round() -
          durationJitter.round() +
          (isWeekend ? 42 : 0);

      // The bottom of the bad week is an all-nighter: to bed at nearly 3am and
      // up for the morning anyway. Only a night that misses badly on both
      // duration and timing reaches the "off track" band, so without one the
      // demo never shows the app's worst case.
      if (daysIn == 22) {
        bedtimeOffset = 255;
        minutes = 200;
      }
      // The catch-up night that always follows one.
      if (daysIn == 24) minutes = schedule.goal.inMinutes + 88;

      minutes = minutes.clamp(180, 11 * 60);

      final bedtimeDate = schedule.crossesMidnight
          ? nightOf.subtract(const Duration(days: 1))
          : nightOf;
      final asleepAt = schedule.bedtime
          .onDate(bedtimeDate)
          .add(Duration(minutes: bedtimeOffset));
      final wokeAt = asleepAt.add(Duration(minutes: minutes));

      results.add(
        SleepNight(
          nightOf: nightOf,
          asleepAt: asleepAt,
          wokeAt: wokeAt,
          source: SleepSource.demo,
          quality: _quality(minutes, bedtimeOffset, schedule, random),
          recordedAt: wokeAt,
          updatedAt: wokeAt,
        ),
      );
    }

    return results;
  }

  /// Linearly interpolates [_arc] at [daysIn], rescaled if the caller asked
  /// for a run shorter or longer than the 30 nights the arc was written for.
  (double, double) _arcAt(int daysIn, int nights) {
    // Guarded because the rescale divides by (nights - 1): a single-night run
    // would produce infinity, and the NaN that follows blows up every
    // downstream .round(). At the arc's native 30 nights this reduces exactly
    // to daysIn, so no special case is needed for it.
    final scaled =
        nights <= 1 ? 0.0 : daysIn * (_arc.last.$1 / (nights - 1));

    for (var i = 0; i < _arc.length - 1; i++) {
      final (atA, shortfallA, driftA) = _arc[i];
      final (atB, shortfallB, driftB) = _arc[i + 1];
      if (scaled > atB) continue;

      final t = (scaled - atA) / (atB - atA);
      return (
        shortfallA + (shortfallB - shortfallA) * t,
        driftA + (driftB - driftA) * t,
      );
    }
    return (_arc.last.$2, _arc.last.$3);
  }

  /// Felt quality tracks duration, but not perfectly: a late night reads worse
  /// than the same hours taken earlier, and people are inconsistent raters.
  int _quality(
    int minutes,
    int bedtimeOffset,
    SleepSchedule schedule,
    Random random,
  ) {
    final ratio = minutes / schedule.goal.inMinutes;
    var score = switch (ratio) {
      >= 0.98 => 5,
      >= 0.92 => 4,
      >= 0.82 => 3,
      >= 0.70 => 2,
      _ => 1,
    };

    if (bedtimeOffset > 75) score -= 1;
    if (random.nextDouble() < 0.22) score += random.nextBool() ? 1 : -1;

    return score.clamp(1, 5);
  }
}
