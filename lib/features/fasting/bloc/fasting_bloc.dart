import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/other_models.dart';
import '../../../data/models/period_models.dart';
import '../../../data/repositories/app_repository.dart';

part 'fasting_event.dart';
part 'fasting_state.dart';

class FastingBloc extends Bloc<FastingEvent, FastingState> {
  FastingBloc(this._repo) : super(const FastingState()) {
    on<LoadFasting>(_onLoad);
    on<UpdateFasting>(_onUpdate);
    on<SetFastingQadhaOwed>(_onSetQadhaOwed);
    on<MarkFastingQadhaComplete>(_onMarkQadhaComplete);
  }

  final AppRepository _repo;

  Future<void> _onLoad(LoadFasting event, Emitter<FastingState> emit) async {
    emit(state.copyWith(isLoading: true));
    final now = DateTime.now();
    final log = await _repo.getFastingLog(now);
    final profile = await _repo.getFastingQadhaProfile();
    final completions = await _repo.getFastingQadhaCompletions();
    final periodStatus = await _repo.getPeriodStatus(now);
    emit(FastingState(
      isLoading: false,
      log: log,
      qadhaProfile: profile,
      qadhaCompletions: completions,
      periodStatus: periodStatus,
    ));
  }

  Future<void> _onUpdate(UpdateFasting event, Emitter<FastingState> emit) async {
    if (state.periodStatus.isOnPeriod) return;
    final log = FastingLog(
      dateKey: AppDateUtils.dateKey(DateTime.now()),
      fasted: event.fasted,
      type: event.type,
      notes: event.notes,
    );
    await _repo.saveFastingLog(log);
    emit(state.copyWith(log: log));
  }

  Future<void> _onSetQadhaOwed(
    SetFastingQadhaOwed event,
    Emitter<FastingState> emit,
  ) async {
    await _repo.setFastingQadhaDaysOwed(
      days: event.days,
      ramadanYear: event.ramadanYear,
      notes: event.notes,
    );
    add(LoadFasting());
  }

  Future<void> _onMarkQadhaComplete(
    MarkFastingQadhaComplete event,
    Emitter<FastingState> emit,
  ) async {
    await _repo.markFastingQadhaComplete(notes: event.notes);
    add(LoadFasting());
  }
}
