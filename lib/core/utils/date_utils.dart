import 'package:intl/intl.dart';

class AppDateUtils {
  static String dateKey(DateTime date) =>
      DateFormat('yyyy-MM-dd').format(DateTime(date.year, date.month, date.day));

  static DateTime startOfDay(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static DateTime startOfWeek(DateTime date) {
    final day = startOfDay(date);
    return day.subtract(Duration(days: day.weekday - 1));
  }

  static DateTime startOfMonth(DateTime date) =>
      DateTime(date.year, date.month, 1);

  static List<DateTime> daysInMonth(DateTime month) {
    final start = startOfMonth(month);
    final end = DateTime(month.year, month.month + 1, 0);
    return List.generate(
      end.day,
      (i) => DateTime(start.year, start.month, i + 1),
    );
  }
}
