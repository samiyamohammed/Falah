import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/reflection_entry.dart';
import '../../../data/repositories/app_repository.dart';

part 'reflection_event.dart';
part 'reflection_state.dart';

class ReflectionBloc extends Bloc<ReflectionEvent, ReflectionState> {
  ReflectionBloc(this._repo) : super(const ReflectionState()) {
    on<LoadReflection>(_onLoad);
    on<SaveReflection>(_onSave);
    on<LoadJournal>(_onJournal);
  }

  final AppRepository _repo;

  Future<void> _onLoad(LoadReflection event, Emitter<ReflectionState> emit) async {
    final key = AppDateUtils.dateKey(DateTime.now());
    final entry = await _repo.getReflection(key);
    emit(state.copyWith(todayEntry: entry));
  }

  Future<void> _onSave(SaveReflection event, Emitter<ReflectionState> emit) async {
    final entry = ReflectionEntry(
      dateKey: AppDateUtils.dateKey(DateTime.now()),
      allPrayersDone: event.allPrayersDone,
      quranRead: event.quranRead,
      bestDeed: event.bestDeed,
      improveTomorrow: event.improveTomorrow,
      createdAt: DateTime.now(),
    );
    await _repo.saveReflection(entry);
    emit(state.copyWith(todayEntry: entry, saved: true));
  }

  Future<void> _onJournal(LoadJournal event, Emitter<ReflectionState> emit) async {
    final journal = await _repo.getAllReflections();
    emit(state.copyWith(journal: journal));
  }
}
