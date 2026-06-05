import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/daily_log.dart';
import '../../../data/repositories/app_repository.dart';

part 'dhikr_event.dart';
part 'dhikr_state.dart';

class DhikrBloc extends Bloc<DhikrEvent, DhikrState> {
  DhikrBloc(this._repo) : super(const DhikrState()) {
    on<LoadDhikr>(_onLoad);
    on<ToggleMorningAdhkar>(_onMorning);
    on<ToggleEveningAdhkar>(_onEvening);
    on<IncrementDhikr>(_onIncrement);
  }

  final AppRepository _repo;

  Future<void> _onLoad(LoadDhikr event, Emitter<DhikrState> emit) async {
    final log = await _repo.getOrCreateDailyLog(DateTime.now());
    emit(DhikrState(dailyLog: log));
  }

  Future<void> _onMorning(
    ToggleMorningAdhkar event,
    Emitter<DhikrState> emit,
  ) async {
    await _repo.updateDhikr(
      date: DateTime.now(),
      morningAdhkar: event.value,
    );
    add(const LoadDhikr());
  }

  Future<void> _onEvening(
    ToggleEveningAdhkar event,
    Emitter<DhikrState> emit,
  ) async {
    await _repo.updateDhikr(
      date: DateTime.now(),
      eveningAdhkar: event.value,
    );
    add(const LoadDhikr());
  }

  Future<void> _onIncrement(
    IncrementDhikr event,
    Emitter<DhikrState> emit,
  ) async {
    final log = await _repo.getOrCreateDailyLog(DateTime.now());
    await _repo.updateDhikr(
      date: DateTime.now(),
      customCount: log.dhikr.customCount + 1,
    );
    add(const LoadDhikr());
  }
}
