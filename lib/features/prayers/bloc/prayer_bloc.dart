import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/daily_log.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/period_models.dart';
import '../../../data/repositories/app_repository.dart';

part 'prayer_event.dart';
part 'prayer_state.dart';

class PrayerBloc extends Bloc<PrayerEvent, PrayerState> {
  PrayerBloc(this._repo) : super(const PrayerState()) {
    on<LoadPrayers>(_onLoad);
    on<TogglePrayerCompleted>(_onToggleCompleted);
    on<TogglePrayerOnTime>(_onToggleOnTime);
    on<TogglePrayerCongregation>(_onToggleCongregation);
  }

  final AppRepository _repo;

  Future<void> _onLoad(LoadPrayers event, Emitter<PrayerState> emit) async {
    emit(state.copyWith(isLoading: true));
    final now = DateTime.now();
    final log = await _repo.getOrCreateDailyLog(now);
    final streak = await _repo.getPrayerStreak();
    final periodStatus = await _repo.getPeriodStatus(now);
    final month = DateTime.now();
    final logs = await _repo.getLogsInRange(
      DateTime(month.year, month.month, 1),
      DateTime.now(),
    );
    final completed = logs.fold<int>(
      0,
      (sum, l) => sum + l.prayersCompleted,
    );
    final rate = logs.isEmpty ? 0.0 : completed / (logs.length * 5);

    emit(PrayerState(
      isLoading: false,
      dailyLog: log,
      streak: streak,
      monthlyRate: rate,
      heatmap: logs,
      periodStatus: periodStatus,
    ));
  }

  Future<void> _update(Emitter<PrayerState> emit) async {
    add(const LoadPrayers());
  }

  Future<void> _onToggleCompleted(
    TogglePrayerCompleted event,
    Emitter<PrayerState> emit,
  ) async {
    if (state.periodStatus.isOnPeriod) return;
    await _repo.updatePrayer(
      date: DateTime.now(),
      name: event.name,
      completed: event.value,
    );
    await _update(emit);
  }

  Future<void> _onToggleOnTime(
    TogglePrayerOnTime event,
    Emitter<PrayerState> emit,
  ) async {
    if (state.periodStatus.isOnPeriod) return;
    await _repo.updatePrayer(
      date: DateTime.now(),
      name: event.name,
      onTime: event.value,
    );
    await _update(emit);
  }

  Future<void> _onToggleCongregation(
    TogglePrayerCongregation event,
    Emitter<PrayerState> emit,
  ) async {
    if (state.periodStatus.isOnPeriod) return;
    await _repo.updatePrayer(
      date: DateTime.now(),
      name: event.name,
      inCongregation: event.value,
    );
    await _update(emit);
  }
}
