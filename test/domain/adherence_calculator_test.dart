import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_helper/domain/models/adherence.dart';
import 'package:sleep_helper/domain/models/clock_time.dart';
import 'package:sleep_helper/domain/models/sleep_night.dart';
import 'package:sleep_helper/domain/models/sleep_schedule.dart';
import 'package:sleep_helper/domain/services/adherence_calculator.dart';

void main() {
  const calc = AdherenceCalculator();
  const schedule = SleepSchedule(
    goal: Duration(hours: 8),
    bedtime: ClockTime(23 * 60),
    wakeTime: ClockTime(7 * 60),
  );

  SleepNight night({required DateTime asleep, required DateTime woke}) {
    final now = DateTime(2026, 9, 2, 8);
    return SleepNight(
      nightOf: SleepNight.resolveNightOf(asleepAt: asleep, wokeAt: woke),
      asleepAt: asleep,
      wokeAt: woke,
      recordedAt: now,
      updatedAt: now,
    );
  }

  test('a night exactly on plan scores 100 and no delta', () {
    final result = calc.evaluate(
      night(
        asleep: DateTime(2026, 9, 1, 23, 0),
        woke: DateTime(2026, 9, 2, 7, 0),
      ),
      schedule,
    )!;

    expect(result.delta, Duration.zero);
    expect(result.score, closeTo(100, 0.01));
    expect(result.band, AdherenceBand.onTrack);
  });

  test('duration crossing midnight is computed correctly', () {
    final result = calc.evaluate(
      night(
        asleep: DateTime(2026, 9, 1, 23, 30),
        woke: DateTime(2026, 9, 2, 7, 0),
      ),
      schedule,
    )!;

    expect(result.delta, const Duration(minutes: -30));
    expect(result.isShort, isTrue);
  });

  test('an hour short of goal scores 88 on duration', () {
    final result = calc.evaluate(
      night(
        asleep: DateTime(2026, 9, 1, 23, 0),
        woke: DateTime(2026, 9, 2, 6, 0),
      ),
      schedule,
    )!;

    expect(result.durationScore, closeTo(88, 0.01));
  });

  test('up to an hour over goal is not penalised', () {
    final result = calc.evaluate(
      night(
        asleep: DateTime(2026, 9, 1, 23, 0),
        woke: DateTime(2026, 9, 2, 8, 0),
      ),
      schedule,
    )!;

    expect(result.delta, const Duration(hours: 1));
    expect(result.durationScore, closeTo(100, 0.01));
  });

  test('bedtime lateness is measured around the clock, not across it', () {
    // Asleep at 00:30 against a 23:00 target is 90 minutes late, not 1350.
    final result = calc.evaluate(
      night(
        asleep: DateTime(2026, 9, 2, 0, 30),
        woke: DateTime(2026, 9, 2, 7, 0),
      ),
      schedule,
    )!;

    expect(result.timingScore, closeTo(100 - 0.5 * 90, 0.01));
  });

  test('a night without both endpoints is not scored at all', () {
    final now = DateTime(2026, 9, 2, 8);
    final unresolved = SleepNight(
      nightOf: DateTime(2026, 9, 2),
      asleepAt: DateTime(2026, 9, 1, 23, 0),
      recordedAt: now,
      updatedAt: now,
    );

    expect(calc.evaluate(unresolved, schedule), isNull,
        reason: 'an unresolved night is not a zero-hour night');
  });

  test('scores never fall outside 0-100', () {
    final terrible = calc.evaluate(
      night(
        asleep: DateTime(2026, 9, 2, 4, 0),
        woke: DateTime(2026, 9, 2, 5, 0),
      ),
      schedule,
    )!;

    expect(terrible.score, inInclusiveRange(0, 100));
    expect(terrible.band, AdherenceBand.offTrack);
  });

  group('night keys', () {
    test('evening bedtime belongs to the next morning', () {
      expect(
        SleepNight.resolveNightOf(asleepAt: DateTime(2026, 9, 1, 23, 40)),
        DateTime(2026, 9, 2),
      );
    });

    test('after-midnight bedtime belongs to the same date', () {
      expect(
        SleepNight.resolveNightOf(asleepAt: DateTime(2026, 9, 2, 1, 15)),
        DateTime(2026, 9, 2),
      );
    });

    test('wake time wins when both endpoints are known', () {
      expect(
        SleepNight.resolveNightOf(
          asleepAt: DateTime(2026, 9, 1, 23, 40),
          wokeAt: DateTime(2026, 9, 2, 7, 20),
        ),
        DateTime(2026, 9, 2),
      );
    });
  });
}
