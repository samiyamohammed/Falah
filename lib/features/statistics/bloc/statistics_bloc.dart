import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/daily_log.dart';
import '../../../data/repositories/app_repository.dart';

part 'statistics_event.dart';
part 'statistics_state.dart';

class StatisticsBloc extends Bloc<StatisticsEvent, StatisticsState> {
  StatisticsBloc(this._repo) : super(const StatisticsState()) {
    on<LoadStatistics>(_onLoad);
  }

  final AppRepository _repo;

  Future<void> _onLoad(
    LoadStatistics event,
    Emitter<StatisticsState> emit,
  ) async {
    emit(const StatisticsState(isLoading: true));
    final now = DateTime.now();
    final monthStart = AppDateUtils.startOfMonth(now);
    final yearStart = DateTime(now.year, 1, 1);

    final monthLogs = await _repo.getLogsInRange(monthStart, now);
    final yearLogs = await _repo.getLogsInRange(yearStart, now);
    final habits = await _repo.getHabits();
    final scores = await _repo.getScoreSummary();

    final prayerRate = _prayerRate(monthLogs);
    final quranRate = _quranRate(monthLogs);

    emit(StatisticsState(
      isLoading: false,
      monthLogs: monthLogs,
      yearLogs: yearLogs,
      prayerCompletionRate: prayerRate,
      quranConsistency: quranRate,
      habitStreaks: {
        for (final h in habits) h.name: h.currentStreak,
      },
      todayScore: scores['today'] ?? 0,
      weeklyScore: scores['weekly'] ?? 0,
      monthlyScore: scores['monthly'] ?? 0,
      weeklyTrend: await _repo.getWeeklyTrend(),
    ));
  }

  double _prayerRate(List<DailyLog> logs) {
    if (logs.isEmpty) return 0;
    final total = logs.fold<int>(0, (s, l) => s + l.prayersCompleted);
    return total / (logs.length * 5);
  }

  double _quranRate(List<DailyLog> logs) {
    if (logs.isEmpty) return 0;
    final met = logs.where((l) => l.quran.goalMet).length;
    return met / logs.length;
  }
}
