import '../../core/date_utils.dart';
import '../models/sleep_schedule.dart';

/// The kinds of prompt the app can raise for a night.
enum NudgeKind {
  windDown,
  noScreens,
  bedtime,
  checkIn;

  String get channelId => switch (this) {
        NudgeKind.windDown || NudgeKind.noScreens => 'wind_down',
        NudgeKind.bedtime => 'bedtime',
        NudgeKind.checkIn => 'check_in',
      };
}

/// A prompt resolved to a concrete instant.
class Nudge {
  const Nudge({
    required this.kind,
    required this.at,
    required this.nightOf,
    required this.title,
    required this.body,
  });

  final NudgeKind kind;
  final DateTime at;

  /// The night this prompt belongs to, keyed by wake date.
  final DateTime nightOf;
  final String title;
  final String body;

  /// Stable id so the same prompt can be cancelled or replaced.
  int get id =>
      Object.hash(kind.index, nightOf.year, nightOf.month, nightOf.day) &
      0x7fffffff;
}

/// Resolves a [SleepSchedule] into dated instants.
///
/// All of this is pure arithmetic over dates, which means it can be verified
/// exhaustively in unit tests without a device, a plugin, or a real clock.
class ScheduleCalculator {
  const ScheduleCalculator();

  /// The instant the user intends to be asleep for the night keyed [nightOf].
  ///
  /// When the window crosses midnight the bedtime falls on the previous day.
  DateTime bedtimeFor(DateTime nightOf, SleepSchedule schedule) {
    final date = schedule.crossesMidnight
        ? dateOnly(nightOf).subtract(const Duration(days: 1))
        : dateOnly(nightOf);
    return schedule.bedtime.onDate(date);
  }

  /// The intended wake instant for the night keyed [nightOf].
  DateTime wakeFor(DateTime nightOf, SleepSchedule schedule) =>
      schedule.wakeTime.onDate(dateOnly(nightOf));

  /// The night key the user is currently working toward.
  ///
  /// Before the wake time it is still "tonight" that is being planned; once the
  /// wake time has passed the focus moves to the next night.
  DateTime currentNightOf(DateTime now, SleepSchedule schedule) {
    final todaysWake = schedule.wakeTime.onDate(now);
    if (now.isBefore(todaysWake)) return dateOnly(now);
    return dateOnly(now.add(const Duration(days: 1)));
  }

  /// The bedtime for the night currently being worked toward.
  ///
  /// This deliberately looks *backward* as well as forward: at 23:40 against an
  /// 23:00 bedtime the answer is 40 minutes ago, which is what lets the home
  /// screen say "past your bedtime" instead of silently rolling to tomorrow.
  DateTime tonightsBedtime(DateTime now, SleepSchedule schedule) =>
      bedtimeFor(currentNightOf(now, schedule), schedule);

  /// Every prompt for the next [days] nights.
  ///
  /// Scheduling a rolling window rather than a single night means the app keeps
  /// working if it is not opened for a while, while staying far below Android's
  /// pending-alarm ceiling.
  List<Nudge> nudgesForWindow(
    DateTime now,
    SleepSchedule schedule, {
    int days = 7,
  }) {
    final nudges = <Nudge>[];
    final firstNight = currentNightOf(now, schedule);

    for (var i = 0; i < days; i++) {
      final nightOf = dateOnly(firstNight).add(Duration(days: i));
      final bedtime = bedtimeFor(nightOf, schedule);
      final wake = wakeFor(nightOf, schedule);
      final bedtimeLabel = schedule.bedtime.format();

      if (schedule.windDownEnabled) {
        nudges.add(Nudge(
          kind: NudgeKind.windDown,
          at: bedtime.subtract(schedule.windDownLead),
          nightOf: nightOf,
          title: 'Wind down',
          body: 'Bed in about an hour. Good time to start closing things out.',
        ));
      }
      if (schedule.noScreensEnabled) {
        nudges.add(Nudge(
          kind: NudgeKind.noScreens,
          at: bedtime.subtract(schedule.noScreensLead),
          nightOf: nightOf,
          title: 'Screens off soon',
          body: 'Your $bedtimeLabel bedtime is close. Time to put the phone down.',
        ));
      }
      if (schedule.bedtimeEnabled) {
        nudges.add(Nudge(
          kind: NudgeKind.bedtime,
          at: bedtime,
          nightOf: nightOf,
          title: 'Bedtime',
          body: 'This is your $bedtimeLabel. Tap when you are heading to bed.',
        ));
      }
      if (schedule.checkInEnabled) {
        nudges.add(Nudge(
          kind: NudgeKind.checkIn,
          at: wake.add(schedule.checkInDelay),
          nightOf: nightOf,
          title: 'Morning',
          body: 'How did you sleep? A quick check-in keeps your trend accurate.',
        ));
      }
    }

    return nudges.where((n) => n.at.isAfter(now)).toList()
      ..sort((a, b) => a.at.compareTo(b.at));
  }
}
