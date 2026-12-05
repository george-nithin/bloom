/// Pure-Dart UTC date-only value object and deterministic clock abstraction.
///
/// All reproductive health date math MUST use [CalendarDate] rather than local
/// [DateTime] arithmetic to eliminate Daylight Saving Time (DST) and timezone
/// off-by-one errors.
final class CalendarDate implements Comparable<CalendarDate> {
  final int year;
  final int month;
  final int day;

  const CalendarDate(this.year, this.month, this.day);

  /// Creates a [CalendarDate] from the calendar components of [dateTime].
  ///
  /// Uses the year/month/day fields directly without timezone conversion so a
  /// local date such as `2026-03-08 23:30` remains `2026-03-08`.
  factory CalendarDate.fromDateTime(DateTime dateTime) =>
      CalendarDate(dateTime.year, dateTime.month, dateTime.day);

  /// Parses an ISO-8601 date or timestamp string (`YYYY-MM-DD` or
  /// `YYYY-MM-DDTHH:mm:ss...`). Returns `null` if invalid.
  static CalendarDate? tryParse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final datePart = raw.contains('T') ? raw.split('T').first : raw.trim();
    final segments = datePart.split('-');
    if (segments.length != 3) return null;
    final y = int.tryParse(segments[0]);
    final m = int.tryParse(segments[1]);
    final d = int.tryParse(segments[2]);
    if (y == null || m == null || d == null) return null;
    final normalized = DateTime.utc(y, m, d);
    if (normalized.year != y || normalized.month != m || normalized.day != d) {
      return null;
    }
    return CalendarDate(y, m, d);
  }

  /// Converts to midnight UTC [DateTime].
  DateTime toUtcDateTime() => DateTime.utc(year, month, day);

  /// Formats as canonical `YYYY-MM-DD`.
  String toIsoDateString() =>
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';

  /// Adds [days] calendar days using UTC arithmetic (DST-safe).
  CalendarDate addDays(int days) {
    final shifted = DateTime.utc(year, month, day + days);
    return CalendarDate(shifted.year, shifted.month, shifted.day);
  }

  /// Subtracts [days] calendar days using UTC arithmetic (DST-safe).
  CalendarDate subtractDays(int days) => addDays(-days);

  /// Exact number of calendar days from [other] to `this` (`this - other`).
  int daysSince(CalendarDate other) =>
      toUtcDateTime().difference(other.toUtcDateTime()).inDays;

  bool isBefore(CalendarDate other) => compareTo(other) < 0;
  bool isAfter(CalendarDate other) => compareTo(other) > 0;
  bool isOnOrBefore(CalendarDate other) => compareTo(other) <= 0;
  bool isOnOrAfter(CalendarDate other) => compareTo(other) >= 0;

  @override
  int compareTo(CalendarDate other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CalendarDate &&
          year == other.year &&
          month == other.month &&
          day == other.day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => toIsoDateString();
}

/// Deterministic time provider abstraction for reproductive calculations.
abstract interface class Clock {
  /// Returns the current instant in UTC.
  DateTime nowUtc();

  /// Returns today's [CalendarDate] in UTC.
  CalendarDate today() => CalendarDate.fromDateTime(nowUtc());
}

/// Production [Clock] backed by the system UTC clock.
final class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime nowUtc() => DateTime.now().toUtc();

  @override
  CalendarDate today() {
    final local = DateTime.now();
    return CalendarDate(local.year, local.month, local.day);
  }
}

/// Deterministic [Clock] for unit tests and reproducible replays.
final class FixedClock implements Clock {
  final DateTime _fixedUtc;
  final CalendarDate? _fixedToday;

  FixedClock(DateTime fixedInstant, {CalendarDate? todayOverride})
      : _fixedUtc = fixedInstant.toUtc(),
        _fixedToday = todayOverride;

  factory FixedClock.onDate(int year, int month, int day) => FixedClock(
        DateTime.utc(year, month, day, 12),
        todayOverride: CalendarDate(year, month, day),
      );

  @override
  DateTime nowUtc() => _fixedUtc;

  @override
  CalendarDate today() => _fixedToday ?? CalendarDate.fromDateTime(_fixedUtc);
}
