/// Rolling statistics over recent nights.
class SleepTrend {
  const SleepTrend({
    required this.recordedNights,
    required this.windowSize,
    required this.averageDuration,
    required this.sleepDebt,
    required this.averageScore,
    required this.regularity,
  });

  const SleepTrend.empty()
      : recordedNights = 0,
        windowSize = 0,
        averageDuration = null,
        sleepDebt = Duration.zero,
        averageScore = null,
        regularity = null;

  /// How many nights in the window actually had data. Missing nights are
  /// skipped, never counted as zero hours.
  final int recordedNights;
  final int windowSize;

  final Duration? averageDuration;

  /// Rolling sum of (actual - goal), clamped so a bad week cannot render an
  /// unrecoverable-looking number.
  final Duration sleepDebt;

  final double? averageScore;

  /// Standard deviation of sleep midpoints, in minutes. Lower is steadier.
  final double? regularity;

  bool get hasData => recordedNights > 0;

  RegularityBand? get regularityBand {
    final value = regularity;
    return value == null ? null : RegularityBand.forMinutes(value);
  }
}

/// Sleep regularity predicts how rested someone feels about as well as total
/// duration does, so it is worth surfacing alongside the hours.
enum RegularityBand {
  veryConsistent('Very consistent'),
  consistent('Consistent'),
  variable('Variable'),
  irregular('Irregular');

  const RegularityBand(this.label);

  final String label;

  static RegularityBand forMinutes(double stdDevMinutes) {
    if (stdDevMinutes <= 30) return RegularityBand.veryConsistent;
    if (stdDevMinutes <= 60) return RegularityBand.consistent;
    if (stdDevMinutes <= 105) return RegularityBand.variable;
    return RegularityBand.irregular;
  }

  String get detail => switch (this) {
        RegularityBand.veryConsistent =>
          'Your sleep lands at nearly the same time every night.',
        RegularityBand.consistent => 'Your schedule holds steady most nights.',
        RegularityBand.variable => 'Your timing moves around by an hour or two.',
        RegularityBand.irregular =>
          'Your timing swings widely. Steadying it often helps more than adding hours.',
      };
}
