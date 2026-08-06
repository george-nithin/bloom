extension DateOnly on DateTime {
  /// Returns a new DateTime instance with the same year, month, and day,
  /// but with the time set to midnight (00:00:00).
  /// This is highly useful for comparing dates without time components.
  DateTime get dateOnly => DateTime(year, month, day);

  /// Checks if this date is the exact same day as [other]
  bool isSameDay(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }
}
