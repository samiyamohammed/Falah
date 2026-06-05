import '../../data/models/period_models.dart';
import 'date_utils.dart';

class PeriodHelper {
  static bool isOnPeriod(
    DateTime date,
    List<PeriodCycle> cycles,
    PeriodSettings settings,
  ) {
    final day = AppDateUtils.startOfDay(date);
    final today = AppDateUtils.startOfDay(DateTime.now());

    for (final cycle in cycles) {
      final start = AppDateUtils.startOfDay(cycle.startDate);
      if (day.isBefore(start)) continue;

      if (cycle.endDate != null) {
        final end = AppDateUtils.startOfDay(cycle.endDate!);
        if (!day.isAfter(end)) return true;
      } else {
        if (day.isAfter(today)) continue;
        final daysSince = day.difference(start).inDays + 1;
        if (daysSince <= settings.averagePeriodLength + 3) return true;
      }
    }
    return false;
  }

  static PeriodCycle? activeCycle(
    List<PeriodCycle> cycles,
    PeriodSettings settings,
  ) {
    final today = AppDateUtils.startOfDay(DateTime.now());
    if (!isOnPeriod(today, cycles, settings)) return null;

    final ongoing = cycles.where((c) => c.endDate == null).toList()
      ..sort((a, b) => b.startDate.compareTo(a.startDate));
    if (ongoing.isNotEmpty) return ongoing.first;

    for (final cycle in cycles) {
      if (isOnPeriod(today, [cycle], settings)) return cycle;
    }
    return null;
  }

  static int? currentDayOfCycle(PeriodCycle? cycle, DateTime date) {
    if (cycle == null) return null;
    final start = AppDateUtils.startOfDay(cycle.startDate);
    final day = AppDateUtils.startOfDay(date);
    if (day.isBefore(start)) return null;
    return day.difference(start).inDays + 1;
  }

  static DateTime? predictNextPeriodStart(
    List<PeriodCycle> cycles,
    PeriodSettings settings,
  ) {
    if (cycles.isEmpty) return null;
    final sorted = [...cycles]
      ..sort((a, b) => b.startDate.compareTo(a.startDate));
    final last = sorted.first;
    final anchor = last.endDate ?? last.startDate;
    return AppDateUtils.startOfDay(
      anchor.add(Duration(days: settings.averageCycleLength)),
    );
  }

  static int computeAverageCycleLength(List<PeriodCycle> completed) {
    final ended = completed.where((c) => c.endDate != null).toList()
      ..sort((a, b) => a.startDate.compareTo(b.startDate));
    if (ended.length < 2) return 28;

    final gaps = <int>[];
    for (var i = 1; i < ended.length; i++) {
      gaps.add(ended[i].startDate.difference(ended[i - 1].startDate).inDays);
    }
    return (gaps.reduce((a, b) => a + b) / gaps.length).round();
  }
}
