import '../../core/formatting.dart';

/// A wall-clock time of day, independent of any date.
///
/// Deliberately not Flutter's `TimeOfDay` so the domain layer stays pure Dart
/// and testable without a Flutter binding.
class ClockTime implements Comparable<ClockTime> {
  const ClockTime(this.minutesSinceMidnight)
      : assert(minutesSinceMidnight >= 0 && minutesSinceMidnight < 1440);

  factory ClockTime.of(int hour, int minute) => ClockTime(hour * 60 + minute);

  factory ClockTime.fromDateTime(DateTime value) =>
      ClockTime(value.hour * 60 + value.minute);

  final int minutesSinceMidnight;

  int get hour => minutesSinceMidnight ~/ 60;
  int get minute => minutesSinceMidnight % 60;

  /// Applies this time of day to [date], keeping the date's calendar day.
  DateTime onDate(DateTime date) =>
      DateTime(date.year, date.month, date.day, hour, minute);

  /// Shortest distance to [other] treating the clock as a circle, so 23:00 and
  /// 00:30 are 90 minutes apart rather than 1350.
  int circularDistanceTo(ClockTime other) {
    final raw = (other.minutesSinceMidnight - minutesSinceMidnight).abs() % 1440;
    return raw > 720 ? 1440 - raw : raw;
  }

  String format({bool use24h = false}) =>
      formatClockMinutes(minutesSinceMidnight, use24h: use24h);

  @override
  int compareTo(ClockTime other) =>
      minutesSinceMidnight.compareTo(other.minutesSinceMidnight);

  @override
  bool operator ==(Object other) =>
      other is ClockTime && other.minutesSinceMidnight == minutesSinceMidnight;

  @override
  int get hashCode => minutesSinceMidnight.hashCode;

  @override
  String toString() => 'ClockTime(${format(use24h: true)})';
}
