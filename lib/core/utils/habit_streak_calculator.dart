import '../../data/models/bad_habit.dart';
import 'date_utils.dart';

class HabitStreakCalculator {
  static ({int current, int longest}) computeStreaks(List<HabitDayLog> logs) {
    if (logs.isEmpty) return (current: 0, longest: 0);

    final cleanDates = logs
        .where((l) => l.isClean)
        .map((l) => AppDateUtils.startOfDay(DateTime.parse(l.dateKey)))
        .toSet()
        .toList()
      ..sort();

    if (cleanDates.isEmpty) return (current: 0, longest: 0);

    var longest = 1;
    var run = 1;
    for (var i = 1; i < cleanDates.length; i++) {
      final diff = cleanDates[i].difference(cleanDates[i - 1]).inDays;
      if (diff == 1) {
        run++;
        if (run > longest) longest = run;
      } else {
        run = 1;
      }
    }

    final today = AppDateUtils.startOfDay(DateTime.now());
    final yesterday = today.subtract(const Duration(days: 1));
    final cleanSet = cleanDates.toSet();

    var current = 0;
    var cursor = cleanSet.contains(today) ? today : yesterday;
    if (!cleanSet.contains(cursor)) return (current: 0, longest: longest);

    while (cleanSet.contains(cursor)) {
      current++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    return (current: current, longest: longest);
  }

  static ({int clean, int failed, double rate}) monthStats(
    List<HabitDayLog> logs,
    DateTime month,
  ) {
    final prefix = '${month.year}-${month.month.toString().padLeft(2, '0')}';
    final monthLogs =
        logs.where((l) => l.dateKey.startsWith(prefix)).toList();
    final clean = monthLogs.where((l) => l.isClean).length;
    final failed = monthLogs.where((l) => l.status == HabitDayStatus.failed).length;
    final total = clean + failed;
    return (
      clean: clean,
      failed: failed,
      rate: total == 0 ? 0.0 : clean / total,
    );
  }
}
