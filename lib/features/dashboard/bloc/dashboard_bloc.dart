import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/daily_log.dart';
import '../../../data/models/other_models.dart';
import '../../../data/models/period_models.dart';
import '../../../data/repositories/app_repository.dart';

part 'dashboard_event.dart';
part 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc(this._repo) : super(const DashboardState()) {
    on<LoadDashboard>(_onLoad);
    on<RefreshDashboard>(_onLoad);
  }

  final AppRepository _repo;

  Future<void> _onLoad(DashboardEvent event, Emitter<DashboardState> emit) async {
    emit(state.copyWith(isLoading: true));
    final now = DateTime.now();
    final log = await _repo.getOrCreateDailyLog(now);
    final motivation = await _repo.getDailyMotivation(now);
    final scores = await _repo.getScoreSummary();
    final trend = await _repo.getWeeklyTrend();
    final profile = await _repo.getConsistencyProfile();
    final periodStatus = await _repo.getPeriodStatus(now);

    final items = <String, bool>{
      'fajr': log.prayers[0].completed,
      'dhuhr': log.prayers[1].completed,
      'asr': log.prayers[2].completed,
      'maghrib': log.prayers[3].completed,
      'isha': log.prayers[4].completed,
      'quran': log.quran.goalMet,
      'dhikr': log.dhikr.goalMet,
    };

    final trackable = periodStatus.isOnPeriod
        ? {'quran': items['quran']!, 'dhikr': items['dhikr']!}
        : items;
    final completed = trackable.values.where((v) => v).length;

    emit(DashboardState(
      isLoading: false,
      dailyLog: log,
      motivation: motivation,
      todayScore: scores['today'] ?? 0,
      weeklyScore: scores['weekly'] ?? 0,
      monthlyScore: scores['monthly'] ?? 0,
      weeklyTrend: trend,
      progressPercent:
          trackable.isEmpty ? 0 : completed / trackable.length,
      todayItems: items,
      consistencyLevel: profile.consistencyLevel,
      periodStatus: periodStatus,
    ));
  }
}
