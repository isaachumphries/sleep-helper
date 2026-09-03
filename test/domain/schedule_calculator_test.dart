import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_helper/domain/models/clock_time.dart';
import 'package:sleep_helper/domain/models/sleep_schedule.dart';
import 'package:sleep_helper/domain/services/schedule_calculator.dart';

void main() {
  const calc = ScheduleCalculator();

  const overnight = SleepSchedule(
    bedtime: ClockTime(23 * 60 + 30),
    wakeTime: ClockTime(7 * 60),
  );

  const afterMidnight = SleepSchedule(
    bedtime: ClockTime(60), // 01:00
    wakeTime: ClockTime(9 * 60),
  );

  group('window crossing midnight', () {
    test('bedtime falls on the day before the wake date', () {
      final nightOf = DateTime(2026, 9, 2); // woke Wednesday
      expect(calc.bedtimeFor(nightOf, overnight), DateTime(2026, 9, 1, 23, 30));
      expect(calc.wakeFor(nightOf, overnight), DateTime(2026, 9, 2, 7, 0));
    });

    test('window is measured across midnight, not backwards', () {
      expect(overnight.window, const Duration(hours: 7, minutes: 30));
      expect(overnight.crossesMidnight, isTrue);
    });

    test('a goal larger than the window is reported as a shortfall', () {
      expect(overnight.windowFitsGoal, isFalse);
      expect(overnight.windowSlack, const Duration(minutes: -30));
    });
  });

  group('window entirely after midnight', () {
    test('bedtime stays on the wake date', () {
      final nightOf = DateTime(2026, 9, 2);
      expect(calc.bedtimeFor(nightOf, afterMidnight), DateTime(2026, 9, 2, 1, 0));
      expect(afterMidnight.crossesMidnight, isFalse);
      expect(afterMidnight.window, const Duration(hours: 8));
    });
  });

  group('currentNightOf', () {
    test('late evening is still working toward tomorrow morning', () {
      final now = DateTime(2026, 9, 1, 22, 0);
      expect(calc.currentNightOf(now, overnight), DateTime(2026, 9, 2));
    });

    test('just after midnight still belongs to the same night', () {
      final now = DateTime(2026, 9, 2, 0, 30);
      expect(calc.currentNightOf(now, overnight), DateTime(2026, 9, 2));
    });

    test('after the wake time the focus moves to the next night', () {
      final now = DateTime(2026, 9, 2, 9, 0);
      expect(calc.currentNightOf(now, overnight), DateTime(2026, 9, 3));
    });
  });

  group('nudges', () {
    test('leads land 60 and 30 minutes before bedtime', () {
      final now = DateTime(2026, 9, 1, 12, 0);
      final nudges = calc.nudgesForWindow(now, overnight, days: 1);

      final windDown =
          nudges.firstWhere((n) => n.kind == NudgeKind.windDown);
      final noScreens =
          nudges.firstWhere((n) => n.kind == NudgeKind.noScreens);
      final bedtime = nudges.firstWhere((n) => n.kind == NudgeKind.bedtime);

      expect(windDown.at, DateTime(2026, 9, 1, 22, 30));
      expect(noScreens.at, DateTime(2026, 9, 1, 23, 0));
      expect(bedtime.at, DateTime(2026, 9, 1, 23, 30));
    });

    test('check-in fires after the wake time, not at it', () {
      final now = DateTime(2026, 9, 1, 12, 0);
      final checkIn = calc
          .nudgesForWindow(now, overnight, days: 1)
          .firstWhere((n) => n.kind == NudgeKind.checkIn);

      expect(checkIn.at, DateTime(2026, 9, 2, 7, 30));
      expect(checkIn.at.isAfter(calc.wakeFor(DateTime(2026, 9, 2), overnight)),
          isTrue);
    });

    test('past nudges are never scheduled', () {
      final now = DateTime(2026, 9, 1, 23, 45); // bedtime already gone
      final nudges = calc.nudgesForWindow(now, overnight, days: 2);

      expect(nudges.every((n) => n.at.isAfter(now)), isTrue);
    });

    test('a rolling week stays well under the pending-alarm ceiling', () {
      final now = DateTime(2026, 9, 1, 12, 0);
      final nudges = calc.nudgesForWindow(now, overnight, days: 7);

      expect(nudges.length, lessThanOrEqualTo(28));
      expect(nudges.map((n) => n.id).toSet().length, nudges.length,
          reason: 'ids must be unique so nudges can be replaced individually');
    });

    test('disabled nudges are not scheduled', () {
      final now = DateTime(2026, 9, 1, 12, 0);
      final nudges = calc.nudgesForWindow(
        now,
        overnight.copyWith(windDownEnabled: false, noScreensEnabled: false),
        days: 1,
      );

      expect(nudges.any((n) => n.kind == NudgeKind.windDown), isFalse);
      expect(nudges.any((n) => n.kind == NudgeKind.noScreens), isFalse);
      expect(nudges.any((n) => n.kind == NudgeKind.bedtime), isTrue);
    });
  });
}
