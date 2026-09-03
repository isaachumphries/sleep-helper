import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_helper/domain/models/clock_time.dart';
import 'package:sleep_helper/domain/models/sleep_night.dart';
import 'package:sleep_helper/domain/models/sleep_schedule.dart';
import 'package:sleep_helper/state/providers.dart';

void main() {
  const schedule = SleepSchedule(
    goal: Duration(hours: 8),
    bedtime: ClockTime(23 * 60),
    wakeTime: ClockTime(7 * 60),
  );

  SleepNight complete(int day) {
    final asleep = DateTime(2026, 9, day - 1, 23);
    return SleepNight(
      nightOf: DateTime(2026, 9, day),
      asleepAt: asleep,
      wokeAt: asleep.add(const Duration(hours: 8)),
      recordedAt: asleep,
      updatedAt: asleep,
    );
  }

  test('an evening with nothing logged counts down to bedtime', () {
    final snapshot = buildHomeSnapshot(
      schedule: schedule,
      nights: [complete(1)],
      now: DateTime(2026, 9, 1, 21, 0),
    );

    expect(snapshot.isAsleep, isFalse);
    expect(snapshot.needsCheckIn, isFalse);
    expect(snapshot.untilBedtime, const Duration(hours: 2));
    expect(snapshot.isPastBedtime, isFalse);
  });

  test('the wind-down window is flagged an hour before bedtime', () {
    final snapshot = buildHomeSnapshot(
      schedule: schedule,
      nights: const [],
      now: DateTime(2026, 9, 1, 22, 15),
    );

    expect(snapshot.isWindingDown, isTrue);
  });

  test('the small hours still count as past tonight\'s bedtime', () {
    // 03:00 is inside the sleep window, so the bedtime that matters is the one
    // four hours ago, not the one tomorrow evening.
    final snapshot = buildHomeSnapshot(
      schedule: schedule,
      nights: const [],
      now: DateTime(2026, 9, 2, 3, 0),
    );

    expect(snapshot.isPastBedtime, isTrue);
    expect(snapshot.untilBedtime, const Duration(hours: -4));
  });

  test('past bedtime is reported as a negative countdown', () {
    final snapshot = buildHomeSnapshot(
      schedule: schedule,
      nights: const [],
      now: DateTime(2026, 9, 1, 23, 40),
    );

    expect(snapshot.isPastBedtime, isTrue);
    expect(snapshot.untilBedtime.isNegative, isTrue);
  });

  test('a night in progress takes over the screen', () {
    final inProgress = SleepNight(
      nightOf: DateTime(2026, 9, 2),
      asleepAt: DateTime(2026, 9, 1, 23, 10),
      recordedAt: DateTime(2026, 9, 1, 23, 10),
      updatedAt: DateTime(2026, 9, 1, 23, 10),
    );

    final snapshot = buildHomeSnapshot(
      schedule: schedule,
      nights: [inProgress],
      now: DateTime(2026, 9, 2, 2, 0),
    );

    expect(snapshot.isAsleep, isTrue);
    expect(snapshot.nightInProgress?.asleepAt, inProgress.asleepAt);
  });

  test('an unlogged night raises a check-in once the wake time has passed', () {
    final snapshot = buildHomeSnapshot(
      schedule: schedule,
      nights: const [],
      now: DateTime(2026, 9, 2, 8, 0),
    );

    expect(snapshot.needsCheckIn, isTrue);
    expect(snapshot.pendingCheckInNight, DateTime(2026, 9, 2));
  });

  test('no check-in is raised before the wake time', () {
    final snapshot = buildHomeSnapshot(
      schedule: schedule,
      nights: const [],
      now: DateTime(2026, 9, 2, 3, 0),
    );

    expect(snapshot.needsCheckIn, isFalse);
  });

  test('a logged night clears the check-in', () {
    final snapshot = buildHomeSnapshot(
      schedule: schedule,
      nights: [complete(2)],
      now: DateTime(2026, 9, 2, 8, 0),
    );

    expect(snapshot.needsCheckIn, isFalse);
    expect(snapshot.lastAdherence, isNotNull);
    expect(snapshot.lastAdherence!.score, closeTo(100, 0.01));
  });
}
