import 'dart:math';

import '../../core/date_utils.dart';
import '../models/sleep_night.dart';
import '../models/sleep_schedule.dart';
import '../models/sleep_source.dart';

/// Builds a plausible history so the trends screen has something to say before
/// the user has lived with the app for three weeks.
///
/// The generated arc deliberately starts short and irregular and improves
/// toward the goal, because that is the shape the app exists to produce. Two
/// nights are left out entirely so the chart's gap handling is visible rather
/// than theoretical.
class SampleDataGenerator {
  const SampleDataGenerator();

  /// Fixed seed so the same history appears every time.
  static const int seed = 20260902;

  /// Nights offset back from today that are left unrecorded.
  static const Set<int> _skippedNights = {4, 12};

  List<SleepNight> generate({
    required DateTime today,
    required SleepSchedule schedule,
    int nights = 21,
  }) {
    final random = Random(seed);
    final results = <SleepNight>[];

    for (var offset = nights - 1; offset >= 0; offset--) {
      if (_skippedNights.contains(offset)) continue;

      final nightOf = dateOnly(today).subtract(Duration(days: offset));

      // Progress runs 0 (oldest, struggling) to 1 (most recent, on plan).
      final progress = (nights - 1 - offset) / (nights - 1);

      // Bedtime drifts later the further back you look, and settles as the
      // habit takes hold.
      final drift = (1 - progress) * 70;
      final jitter = (random.nextDouble() - 0.5) * 2 * (18 + (1 - progress) * 40);
      final bedtimeOffset = (drift + jitter).round();

      // Duration climbs from roughly an hour and a half short toward the goal.
      final shortfall = (1 - progress) * 95;
      final durationJitter = (random.nextDouble() - 0.5) * 2 * 28;
      var minutes =
          schedule.goal.inMinutes - shortfall.round() - durationJitter.round();

      // One genuinely rough night, so the UI's worst case is on display.
      if (offset == 8) minutes = schedule.goal.inMinutes - 190;
      // And one long catch-up night after it.
      if (offset == 7) minutes = schedule.goal.inMinutes + 75;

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
          quality: _quality(minutes, schedule),
          recordedAt: wokeAt,
          updatedAt: wokeAt,
        ),
      );
    }

    return results;
  }

  int _quality(int minutes, SleepSchedule schedule) {
    final ratio = minutes / schedule.goal.inMinutes;
    if (ratio >= 0.98) return 5;
    if (ratio >= 0.92) return 4;
    if (ratio >= 0.82) return 3;
    if (ratio >= 0.70) return 2;
    return 1;
  }
}
