import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_helper/domain/models/clock_time.dart';
import 'package:sleep_helper/domain/models/sleep_night.dart';
import 'package:sleep_helper/domain/models/sleep_schedule.dart';
import 'package:sleep_helper/domain/models/trend.dart';
import 'package:sleep_helper/domain/services/trend_calculator.dart';

void main() {
  const calc = TrendCalculator();
  const schedule = SleepSchedule(
    goal: Duration(hours: 8),
    bedtime: ClockTime(23 * 60),
    wakeTime: ClockTime(7 * 60),
  );

  SleepNight night(int day, {required int bedHour, required int bedMinute, required Duration slept}) {
    final asleep = DateTime(2026, 9, day - 1, bedHour, bedMinute);
    final woke = asleep.add(slept);
    final now = DateTime(2026, 9, day, 9);
    return SleepNight(
      nightOf: DateTime(2026, 9, day),
      asleepAt: asleep,
      wokeAt: woke,
      recordedAt: now,
      updatedAt: now,
    );
  }

  SleepNight unresolved(int day) => SleepNight(
        nightOf: DateTime(2026, 9, day),
        asleepAt: DateTime(2026, 9, day - 1, 23),
        recordedAt: DateTime(2026, 9, day, 9),
        updatedAt: DateTime(2026, 9, day, 9),
      );

  test('empty history produces an empty trend, not zeros', () {
    final trend = calc.summarise([], schedule);
    expect(trend.hasData, isFalse);
    expect(trend.averageDuration, isNull);
    expect(trend.averageScore, isNull);
  });

  test('unresolved nights are skipped rather than averaged as zero', () {
    final trend = calc.summarise(
      [
        night(1, bedHour: 23, bedMinute: 0, slept: const Duration(hours: 8)),
        unresolved(2),
        night(3, bedHour: 23, bedMinute: 0, slept: const Duration(hours: 8)),
      ],
      schedule,
    );

    expect(trend.recordedNights, 2);
    expect(trend.averageDuration, const Duration(hours: 8));
  });

  test('sleep debt sums the signed deltas', () {
    final trend = calc.summarise(
      [
        night(1, bedHour: 23, bedMinute: 0, slept: const Duration(hours: 7)),
        night(2, bedHour: 23, bedMinute: 0, slept: const Duration(hours: 6)),
      ],
      schedule,
    );

    expect(trend.sleepDebt, const Duration(hours: -3));
  });

  test('sleep debt is clamped so a bad stretch stays recoverable', () {
    final nights = List.generate(
      7,
      (i) => night(i + 1, bedHour: 2, bedMinute: 0, slept: const Duration(hours: 3)),
    );

    final trend = calc.summarise(nights, schedule);
    expect(trend.sleepDebt, -TrendCalculator.debtLimit);
  });

  test('only the most recent window is considered', () {
    final nights = [
      night(1, bedHour: 23, bedMinute: 0, slept: const Duration(hours: 4)),
      for (var d = 2; d <= 8; d++)
        night(d, bedHour: 23, bedMinute: 0, slept: const Duration(hours: 8)),
    ];

    final trend = calc.summarise(nights, schedule, windowSize: 7);
    expect(trend.recordedNights, 7);
    expect(trend.averageDuration, const Duration(hours: 8));
  });

  group('regularity', () {
    test('an identical schedule has near-zero deviation', () {
      final nights = List.generate(
        5,
        (i) => night(i + 1, bedHour: 23, bedMinute: 0, slept: const Duration(hours: 8)),
      );

      expect(calc.regularityMinutes(nights), closeTo(0, 0.01));
      expect(
        calc.summarise(nights, schedule).regularityBand,
        RegularityBand.veryConsistent,
      );
    });

    test('midpoints either side of midnight stay on one continuous scale', () {
      // 23:00 and 01:00 bedtimes are two hours apart, not twenty-two.
      final nights = [
        night(1, bedHour: 23, bedMinute: 0, slept: const Duration(hours: 8)),
        night(2, bedHour: 1, bedMinute: 0, slept: const Duration(hours: 8)),
      ];

      expect(calc.regularityMinutes(nights), closeTo(60, 0.01));
    });

    test('a single night has no deviation to report', () {
      expect(
        calc.regularityMinutes(
          [night(1, bedHour: 23, bedMinute: 0, slept: const Duration(hours: 8))],
        ),
        isNull,
      );
    });
  });

  group('moving average', () {
    test('gaps do not pull the average toward zero', () {
      final series = <SleepNight?>[
        night(1, bedHour: 23, bedMinute: 0, slept: const Duration(hours: 8)),
        null,
        night(3, bedHour: 23, bedMinute: 0, slept: const Duration(hours: 8)),
      ];

      expect(calc.movingAverageHours(series).last, closeTo(8, 0.01));
    });

    test('a single point is not yet an average', () {
      final series = <SleepNight?>[
        night(1, bedHour: 23, bedMinute: 0, slept: const Duration(hours: 8)),
      ];

      expect(calc.movingAverageHours(series).first, isNull);
    });
  });
}
