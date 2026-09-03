/// Duration and clock formatting shared by the UI layer.
library;

/// "7h 20m", "45m", "8h".
String formatDuration(Duration d) {
  final total = d.inMinutes.abs();
  final hours = total ~/ 60;
  final minutes = total % 60;
  if (hours == 0) return '${minutes}m';
  if (minutes == 0) return '${hours}h';
  return '${hours}h ${minutes}m';
}

/// Signed against a goal: "+15m", "-1h 20m", "on goal".
String formatSignedDuration(Duration d) {
  if (d.inMinutes == 0) return 'on goal';
  final sign = d.isNegative ? '−' : '+';
  return '$sign${formatDuration(d)}';
}

/// "11:30 PM" from minutes since midnight.
String formatClockMinutes(int minutesSinceMidnight, {bool use24h = false}) {
  final m = minutesSinceMidnight % 1440;
  final hour24 = m ~/ 60;
  final minute = m % 60;
  final mm = minute.toString().padLeft(2, '0');
  if (use24h) return '${hour24.toString().padLeft(2, '0')}:$mm';
  final suffix = hour24 < 12 ? 'AM' : 'PM';
  var hour12 = hour24 % 12;
  if (hour12 == 0) hour12 = 12;
  return '$hour12:$mm $suffix';
}
