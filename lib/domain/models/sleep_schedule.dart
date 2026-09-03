import 'clock_time.dart';

/// The user's declared intent: how much sleep they want and when they want it.
class SleepSchedule {
  const SleepSchedule({
    this.goal = const Duration(hours: 8),
    this.bedtime = const ClockTime(22 * 60 + 30),
    this.wakeTime = const ClockTime(6 * 60 + 30),
    this.windDownLead = const Duration(minutes: 60),
    this.noScreensLead = const Duration(minutes: 30),
    this.checkInDelay = const Duration(minutes: 30),
    this.windDownEnabled = true,
    this.noScreensEnabled = true,
    this.bedtimeEnabled = true,
    this.checkInEnabled = true,
  });

  /// Recommended default, but the user is free to set anything in [goalRange].
  static const Duration recommendedGoal = Duration(hours: 8);
  static const Duration minGoal = Duration(hours: 4);
  static const Duration maxGoal = Duration(hours: 12);

  final Duration goal;
  final ClockTime bedtime;
  final ClockTime wakeTime;

  /// How far before bedtime the "wind down" nudge fires.
  final Duration windDownLead;

  /// How far before bedtime the "no screens" nudge fires.
  final Duration noScreensLead;

  /// How long after the target wake time the check-in prompt fires. Firing it
  /// at the alarm itself competes with the alarm and with a half-asleep user.
  final Duration checkInDelay;

  final bool windDownEnabled;
  final bool noScreensEnabled;
  final bool bedtimeEnabled;
  final bool checkInEnabled;

  /// True when the sleep window spans midnight, e.g. 22:30 -> 06:30.
  bool get crossesMidnight =>
      bedtime.minutesSinceMidnight > wakeTime.minutesSinceMidnight;

  /// The time actually available between bedtime and wake time. This can differ
  /// from [goal]; surfacing the mismatch is more useful than hiding it.
  Duration get window {
    final raw =
        wakeTime.minutesSinceMidnight - bedtime.minutesSinceMidnight;
    return Duration(minutes: raw <= 0 ? raw + 1440 : raw);
  }

  /// Negative when the chosen bedtime/wake pair cannot fit the goal.
  Duration get windowSlack => window - goal;

  bool get windowFitsGoal => windowSlack.inMinutes >= 0;

  SleepSchedule copyWith({
    Duration? goal,
    ClockTime? bedtime,
    ClockTime? wakeTime,
    Duration? windDownLead,
    Duration? noScreensLead,
    Duration? checkInDelay,
    bool? windDownEnabled,
    bool? noScreensEnabled,
    bool? bedtimeEnabled,
    bool? checkInEnabled,
  }) {
    return SleepSchedule(
      goal: goal ?? this.goal,
      bedtime: bedtime ?? this.bedtime,
      wakeTime: wakeTime ?? this.wakeTime,
      windDownLead: windDownLead ?? this.windDownLead,
      noScreensLead: noScreensLead ?? this.noScreensLead,
      checkInDelay: checkInDelay ?? this.checkInDelay,
      windDownEnabled: windDownEnabled ?? this.windDownEnabled,
      noScreensEnabled: noScreensEnabled ?? this.noScreensEnabled,
      bedtimeEnabled: bedtimeEnabled ?? this.bedtimeEnabled,
      checkInEnabled: checkInEnabled ?? this.checkInEnabled,
    );
  }
}
