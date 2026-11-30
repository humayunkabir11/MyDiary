import 'package:intl/intl.dart';

/// Small date helpers used across all local modules.
class AppDate {
  AppDate._();

  static String dayKey(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  static DateTime? parseDay(String? key) {
    if (key == null || key.isEmpty) return null;
    try {
      return DateFormat('yyyy-MM-dd').parseStrict(key);
    } catch (_) {
      return null;
    }
  }

  static DateTime today() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  static String greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  static String prettyDate(DateTime d) => DateFormat('EEEE, d MMMM').format(d);

  static String shortDate(DateTime d) => DateFormat('d MMM yyyy').format(d);

  static String timeOfDay(String? hhmm) {
    if (hhmm == null || hhmm.isEmpty) return '';
    try {
      final parts = hhmm.split(':');
      final dt = DateTime(2000, 1, 1, int.parse(parts[0]), int.parse(parts[1]));
      return DateFormat('h:mm a').format(dt);
    } catch (_) {
      return hhmm;
    }
  }

  static String weekdayName(int weekday) =>
      DateFormat('EEEE').format(DateTime(2024, 1, weekday)); // 2024-01-01 = Monday

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static bool isOverdue(String? dayKey) {
    final d = parseDay(dayKey);
    if (d == null) return false;
    return d.isBefore(today());
  }
}
