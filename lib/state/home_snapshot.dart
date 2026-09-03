import '../domain/models/adherence.dart';
import '../domain/models/sleep_night.dart';
import '../domain/models/sleep_schedule.dart';
import '../domain/models/trend.dart';

/// Everything the home screen needs, resolved once so the widgets stay dumb.
class HomeSnapshot {
  const HomeSnapshot({
    required this.schedule,
    required this.now,
    required this.nightInProgress,
    required this.lastNight,
    required this.lastAdherence,
    required this.pendingCheckInNight,
    required this.tonightsBedtime,
    required this.trend,
  });

  final SleepSchedule schedule;
  final DateTime now;

  /// Set once the user has tapped "going to bed" but not yet "I'm up".
  final SleepNight? nightInProgress;

  /// The most recent night with both endpoints recorded.
  final SleepNight? lastNight;
  final Adherence? lastAdherence;

  /// The night key awaiting a check-in, or null when nothing is outstanding.
  final DateTime? pendingCheckInNight;

  /// Tonight's target bedtime. Negative [untilBedtime] means it has passed.
  final DateTime tonightsBedtime;
  final SleepTrend trend;

  bool get isAsleep => nightInProgress != null;
  bool get needsCheckIn => pendingCheckInNight != null;

  Duration get untilBedtime => tonightsBedtime.difference(now);

  /// True in the stretch between the wind-down nudge and bedtime.
  bool get isWindingDown =>
      !isAsleep &&
      !untilBedtime.isNegative &&
      untilBedtime <= schedule.windDownLead;

  /// True once bedtime has passed and the user is still up.
  bool get isPastBedtime => !isAsleep && untilBedtime.isNegative;
}
