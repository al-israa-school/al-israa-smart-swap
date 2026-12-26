import '../constants/app_constants.dart';

/// Pure helpers for Kuwait school-week dates (Sunday = 0 .. Thursday = 4).
abstract final class ArabicDateFormatter {
  /// Converts [DateTime.weekday] (Mon=1..Sun=7) to school day index 0..4.
  /// Friday/Saturday default to Sunday (0).
  static int schoolDayIndexFromDate(DateTime date) {
    switch (date.weekday) {
      case DateTime.sunday:
        return 0;
      case DateTime.monday:
        return 1;
      case DateTime.tuesday:
        return 2;
      case DateTime.wednesday:
        return 3;
      case DateTime.thursday:
        return 4;
      default:
        return 0;
    }
  }

  /// Returns the next valid school date (Sun..Thu) starting from [from].
  static DateTime nextSchoolDate(DateTime from) {
    var cursor = DateTime(from.year, from.month, from.day);
    while (cursor.weekday == DateTime.friday ||
        cursor.weekday == DateTime.saturday) {
      cursor = cursor.add(const Duration(days: 1));
    }
    return cursor;
  }

  /// Adjusts [reference] to match the requested school [dayIndex] (0=Sun..4=Thu)
  /// within the same school week.
  static DateTime dateForSchoolDay(DateTime reference, int dayIndex) {
    final base = nextSchoolDate(reference);
    final currentIdx = schoolDayIndexFromDate(base);
    return base.add(Duration(days: dayIndex - currentIdx));
  }

  /// Formats YYYY-MM-DD for stable storage.
  static String toIsoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Formats "DD / MM / YYYY" matching the official school form.
  static String toDisplayDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    final y = date.year.toString().padLeft(4, '0');
    return '$d / $m / $y';
  }

  static String dayAndDate(DateTime date, int dayIndex) {
    return '${AppConstants.dayName(dayIndex)} — ${toDisplayDate(date)}';
  }
}
