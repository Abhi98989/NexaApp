import 'package:intl/intl.dart';

/// Pre-allocated and cached DateFormat instances to prevent expensive
/// intl symbol table parsing during widget build loops and scrolling.
class AppDateFormats {
  AppDateFormats._();

  static final DateFormat dayMonthYear = DateFormat('dd MMM yyyy');
  static final DateFormat shortDate = DateFormat('yyyy-MM-dd');
  static final DateFormat fullDate = DateFormat('EEEE, dd MMMM yyyy');
  static final DateFormat time12h = DateFormat('hh:mm a');
  static final DateFormat time24h = DateFormat('HH:mm');
  static final DateFormat dateTime12h = DateFormat('dd MMM yyyy, hh:mm a');
  static final DateFormat monthYear = DateFormat('MMMM yyyy');
  static final DateFormat dayOfWeek = DateFormat('EEE');
  static final DateFormat dayOfMonth = DateFormat('dd');

  /// Safely format DateTime to 'dd MMM yyyy', returning fallback if null
  static String formatDate(DateTime? date, {String fallback = 'N/A'}) {
    if (date == null) return fallback;
    try {
      return dayMonthYear.format(date);
    } catch (_) {
      return fallback;
    }
  }

  /// Safely format DateTime to 'hh:mm a', returning fallback if null
  static String formatTime(DateTime? time, {String fallback = '--:--'}) {
    if (time == null) return fallback;
    try {
      return time12h.format(time);
    } catch (_) {
      return fallback;
    }
  }

  /// Safely parse an ISO date string without throwing
  static DateTime? tryParse(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return null;
    return DateTime.tryParse(dateStr);
  }
}
