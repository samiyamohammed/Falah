import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/period_models.dart';
import '../../../data/repositories/app_repository.dart';

part 'period_event.dart';
part 'period_state.dart';

class PeriodBloc extends Bloc<PeriodEvent, PeriodState> {
  PeriodBloc(this._repo) : super(const PeriodState()) {
    on<LoadPeriod>(_onLoad);
    on<StartPeriod>(_onStart);
    on<EndPeriod>(_onEnd);
    on<UpdatePeriodSettings>(_onUpdateSettings);
  }

  final AppRepository _repo;

  Future<void> _onLoad(LoadPeriod event, Emitter<PeriodState> emit) async {
    emit(state.copyWith(isLoading: true));
    final status = await _repo.getPeriodStatus();
    final cycles = await _repo.getPeriodCycles();
    emit(PeriodState(
      isLoading: false,
      status: status,
      cycles: cycles,
    ));
  }

  Future<void> _onStart(StartPeriod event, Emitter<PeriodState> emit) async {
    await _repo.startPeriod(date: event.date);
    add(const LoadPeriod());
  }

  Future<void> _onEnd(EndPeriod event, Emitter<PeriodState> emit) async {
    await _repo.endPeriod(date: event.date);
    add(const LoadPeriod());
  }

  Future<void> _onUpdateSettings(
    UpdatePeriodSettings event,
    Emitter<PeriodState> emit,
  ) async {
    await _repo.savePeriodSettings(event.settings);
    add(const LoadPeriod());
  }
}
