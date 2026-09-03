import '../../core/date_utils.dart';
import 'sleep_source.dart';

/// One recorded night.
///
/// Keyed by [nightOf], which is **the calendar date the user woke up on**.
/// Sleeping 23:40 Monday to 07:20 Tuesday is "Tuesday's night". Fixing this
/// convention once avoids a whole family of off-by-one-day bugs.
class SleepNight {
  SleepNight({
    required DateTime nightOf,
    this.asleepAt,
    this.wokeAt,
    this.source = SleepSource.manual,
    this.quality,
    this.note,
    required this.recordedAt,
    required this.updatedAt,
  }) : nightOf = dateOnly(nightOf);

  final DateTime nightOf;
  final DateTime? asleepAt;
  final DateTime? wokeAt;
  final SleepSource source;

  /// Optional subjective rating, 1-5. Cheap to collect, and it makes a
  /// semester of data far more interesting to look back on.
  final int? quality;
  final String? note;
  final DateTime recordedAt;
  final DateTime updatedAt;

  Duration? get duration {
    final start = asleepAt;
    final end = wokeAt;
    if (start == null || end == null) return null;
    final d = end.difference(start);
    return d.isNegative ? null : d;
  }

  double? get hours {
    final d = duration;
    return d == null ? null : d.inMinutes / 60.0;
  }

  /// A night is only complete once both ends are known.
  bool get isComplete => duration != null;

  /// The user has tapped "going to bed" but not yet "I'm up".
  bool get isInProgress => asleepAt != null && wokeAt == null;

  /// Determines the night key from whichever endpoints are known.
  ///
  /// Falling asleep in the evening belongs to the *next* day's night; falling
  /// asleep after midnight belongs to the current day's.
  static DateTime resolveNightOf({DateTime? asleepAt, DateTime? wokeAt}) {
    if (wokeAt != null) return dateOnly(wokeAt);
    if (asleepAt != null) {
      return asleepAt.hour >= 18
          ? dateOnly(asleepAt.add(const Duration(days: 1)))
          : dateOnly(asleepAt);
    }
    throw ArgumentError('resolveNightOf needs at least one endpoint');
  }

  SleepNight copyWith({
    DateTime? nightOf,
    DateTime? asleepAt,
    DateTime? wokeAt,
    SleepSource? source,
    int? quality,
    String? note,
    DateTime? recordedAt,
    DateTime? updatedAt,
    bool clearQuality = false,
    bool clearNote = false,
  }) {
    return SleepNight(
      nightOf: nightOf ?? this.nightOf,
      asleepAt: asleepAt ?? this.asleepAt,
      wokeAt: wokeAt ?? this.wokeAt,
      source: source ?? this.source,
      quality: clearQuality ? null : (quality ?? this.quality),
      note: clearNote ? null : (note ?? this.note),
      recordedAt: recordedAt ?? this.recordedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
