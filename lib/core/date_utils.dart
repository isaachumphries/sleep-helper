/// Strips the time component, leaving a local midnight marker for the date.
DateTime dateOnly(DateTime value) => DateTime(value.year, value.month, value.day);

/// True when both instants fall on the same calendar day.
bool isSameDate(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Whole days between two dates, ignoring time of day.
int daysBetween(DateTime from, DateTime to) =>
    dateOnly(to).difference(dateOnly(from)).inDays;
