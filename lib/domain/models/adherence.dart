/// How well a single night matched the plan.
///
/// Deliberately three separate values rather than one blended number: they
/// answer different questions, and only some of them are actionable.
class Adherence {
  const Adherence({
    required this.delta,
    required this.durationScore,
    required this.timingScore,
    required this.score,
  });

  /// Signed difference from the goal. This is the "higher or lower": negative
  /// means short of the goal, positive means over it.
  final Duration delta;

  /// 0-100 for how close the total was to the goal.
  final double durationScore;

  /// 0-100 for how close bedtime and wake time were to the plan. Null when the
  /// night has no timestamps to compare, only a duration.
  final double? timingScore;

  /// The blended 0-100 "closeness" value.
  final double score;

  AdherenceBand get band => AdherenceBand.forScore(score);

  bool get isShort => delta.isNegative;
}

enum AdherenceBand {
  onTrack('On track'),
  close('Close'),
  drifting('Drifting'),
  offTrack('Off track');

  const AdherenceBand(this.label);

  final String label;

  static AdherenceBand forScore(double score) {
    if (score >= 80) return AdherenceBand.onTrack;
    if (score >= 60) return AdherenceBand.close;
    if (score >= 40) return AdherenceBand.drifting;
    return AdherenceBand.offTrack;
  }

  /// Copy is forward-looking on purpose. Framing a bad night as a failure
  /// produces anxiety about sleep, which makes sleep worse - the app would be
  /// working against its own goal.
  String get encouragement => switch (this) {
        AdherenceBand.onTrack => 'This is what on-plan looks like.',
        AdherenceBand.close => 'Close to plan. Small adjustment and you are there.',
        AdherenceBand.drifting => 'Drifting a little. Tonight is a fresh start.',
        AdherenceBand.offTrack => 'Rough night. Tonight\'s plan is unchanged.',
      };
}
