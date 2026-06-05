import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/bad_habit.dart';
import '../../../data/repositories/app_repository.dart';

part 'habit_event.dart';
part 'habit_state.dart';

class HabitBloc extends Bloc<HabitEvent, HabitState> {
  HabitBloc(this._repo) : super(const HabitState()) {
    on<LoadHabits>(_onLoadSummaries);
    on<LoadHabitDetail>(_onLoadDetail);
    on<ChangeHabitMonth>(_onChangeMonth);
    on<SetHabitDay>(_onSetDay);
    on<CreateHabit>(_onCreate);
    on<ClearHabitFeedback>(_onClearFeedback);
    on<RecordRelapse>(_onRelapse);
  }

  final AppRepository _repo;

  Future<void> _onLoadSummaries(
    LoadHabits event,
    Emitter<HabitState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    final summaries = await _repo.getHabitSummaries();
    emit(state.copyWith(isLoading: false, summaries: summaries));
  }

  Future<void> _onLoadDetail(
    LoadHabitDetail event,
    Emitter<HabitState> emit,
  ) async {
    emit(state.copyWith(isLoadingDetail: true));
    final habit = await _repo.getHabit(event.habitId);
    if (habit == null) {
      emit(state.copyWith(isLoadingDetail: false));
      return;
    }
    final month = event.month ?? DateTime.now();
    final dayMap = await _repo.getHabitDayMap(event.habitId);
    final stats = await _repo.getHabitMonthStats(event.habitId, month);

    emit(state.copyWith(
      isLoadingDetail: false,
      detail: HabitDetailState(
        habit: habit,
        dayLogs: dayMap,
        visibleMonth: DateTime(month.year, month.month, 1),
        monthCleanRate: stats.rate,
        monthCleanCount: stats.clean,
        monthFailedCount: stats.failed,
      ),
    ));
  }

  Future<void> _onChangeMonth(
    ChangeHabitMonth event,
    Emitter<HabitState> emit,
  ) async {
    add(LoadHabitDetail(habitId: event.habitId, month: event.month));
  }

  Future<void> _onSetDay(
    SetHabitDay event,
    Emitter<HabitState> emit,
  ) async {
    final result = await _repo.setHabitDay(
      habitId: event.habitId,
      date: event.date,
      status: event.status,
      notes: event.notes,
    );

    final tone = event.status == HabitDayStatus.clean
        ? HabitFeedbackTone.success
        : HabitFeedbackTone.setback;

    emit(state.copyWith(
      feedback: HabitFeedback(
        message: result.message ?? '',
        tone: tone,
      ),
    ));

    add(LoadHabitDetail(
      habitId: event.habitId,
      month: state.detail?.visibleMonth,
    ));
    add(const LoadHabits());
  }

  Future<void> _onCreate(CreateHabit event, Emitter<HabitState> emit) async {
    await _repo.createHabit(event.name);
    add(const LoadHabits());
  }

  Future<void> _onClearFeedback(
    ClearHabitFeedback event,
    Emitter<HabitState> emit,
  ) async {
    emit(state.copyWith(clearFeedback: true));
  }

  Future<void> _onRelapse(RecordRelapse event, Emitter<HabitState> emit) async {
    final result = await _repo.setHabitDay(
      habitId: event.habitId,
      date: DateTime.now(),
      status: HabitDayStatus.failed,
      notes: event.notes,
    );
    emit(state.copyWith(
      feedback: HabitFeedback(
        message: result.message ?? '',
        tone: HabitFeedbackTone.setback,
      ),
    ));
    add(LoadHabitDetail(habitId: event.habitId));
    add(const LoadHabits());
  }
}
