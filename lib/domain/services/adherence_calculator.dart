import '../models/adherence.dart';
import '../models/clock_time.dart';
import '../models/sleep_night.dart';
import '../models/sleep_schedule.dart';

/// Scoring constants, gathered here so they can be tuned in one place.
class AdherenceWeights {
  const AdherenceWeights();

  /// Points lost per hour short of the goal. One hour short scores 88.
  static const double deficitPenaltyPerHour = 12;

  /// Points lost per hour of oversleep beyond the free margin.
  static const double surplusPenaltyPerHour = 4;

  /// Sleeping up to this much over goal costs nothing. Penalising every minute
  /// of oversleep teaches users to under-report, which poisons the data.
  static const Duration freeSurplus = Duration(hours: 1);

  /// Points lost per minute of lateness to bed.
  static const double bedtimePenaltyPerMinute = 0.5;

  /// Wake time is weighted lighter - it is less under the user's control.
  static const double wakePenaltyPerMinute = 0.33;

  static const double durationWeight = 0.65;
  static const double timingWeight = 0.35;
}

/// Turns a recorded night into the numbers the UI shows.
class AdherenceCalculator {
  const AdherenceCalculator();

  /// Returns null for a night with no usable duration - an unresolved night is
  /// not a zero-hour night, and must never be scored as one.
  Adherence? evaluate(SleepNight night, SleepSchedule schedule) {
    final duration = night.duration;
    if (duration == null) return null;

    final delta = duration - schedule.goal;
    final durationScore = _durationScore(duration, schedule.goal);
    final timingScore = _timingScore(night, schedule);

    final score = timingScore == null
        ? durationScore
        : durationScore * AdherenceWeights.durationWeight +
            timingScore * AdherenceWeights.timingWeight;

    return Adherence(
      delta: delta,
      durationScore: durationScore,
      timingScore: timingScore,
      score: score.clamp(0, 100),
    );
  }

  double _durationScore(Duration actual, Duration goal) {
    final deficitHours =
        (goal - actual).inMinutes.clamp(0, 1 << 30) / 60.0;
    final surplus = actual - goal - AdherenceWeights.freeSurplus;
    final surplusHours = surplus.inMinutes.clamp(0, 1 << 30) / 60.0;

    final score = 100 -
        AdherenceWeights.deficitPenaltyPerHour * deficitHours -
        AdherenceWeights.surplusPenaltyPerHour * surplusHours;
    return score.clamp(0, 100).toDouble();
  }

  double? _timingScore(SleepNight night, SleepSchedule schedule) {
    final asleepAt = night.asleepAt;
    final wokeAt = night.wokeAt;
    if (asleepAt == null || wokeAt == null) return null;

    final bedDelta = ClockTime.fromDateTime(asleepAt)
        .circularDistanceTo(schedule.bedtime)
        .toDouble();
    final wakeDelta = ClockTime.fromDateTime(wokeAt)
        .circularDistanceTo(schedule.wakeTime)
        .toDouble();

    final score = 100 -
        AdherenceWeights.bedtimePenaltyPerMinute * bedDelta -
        AdherenceWeights.wakePenaltyPerMinute * wakeDelta;
    return score.clamp(0, 100).toDouble();
  }
}
