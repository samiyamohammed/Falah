import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/daily_log.dart';
import '../../../data/repositories/app_repository.dart';

part 'quran_event.dart';
part 'quran_state.dart';

class QuranBloc extends Bloc<QuranEvent, QuranState> {
  QuranBloc(this._repo) : super(const QuranState()) {
    on<LoadQuran>(_onLoad);
    on<SetQuranGoal>(_onSetGoal);
    on<AddQuranPages>(_onAddPages);
    on<AddSurah>(_onAddSurah);
  }

  final AppRepository _repo;

  Future<void> _onLoad(LoadQuran event, Emitter<QuranState> emit) async {
    emit(state.copyWith(isLoading: true));
    final log = await _repo.getOrCreateDailyLog(DateTime.now());
    var streak = 0;
    var date = DateTime.now();
    while (true) {
      final d = await _repo.getOrCreateDailyLog(date);
      if (d.quran.goalMet) {
        streak++;
        date = date.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    emit(QuranState(isLoading: false, dailyLog: log, streak: streak));
  }

  Future<void> _onSetGoal(SetQuranGoal event, Emitter<QuranState> emit) async {
    final settings = await _repo.getSettings();
    await _repo.saveSettings(
      settings.copyWith(quranDailyGoalPages: event.pages),
    );
    await _repo.updateQuran(date: DateTime.now(), goalPages: event.pages);
    add(const LoadQuran());
  }

  Future<void> _onAddPages(AddQuranPages event, Emitter<QuranState> emit) async {
    final log = await _repo.getOrCreateDailyLog(DateTime.now());
    await _repo.updateQuran(
      date: DateTime.now(),
      pagesRead: log.quran.pagesRead + event.pages,
    );
    add(const LoadQuran());
  }

  Future<void> _onAddSurah(AddSurah event, Emitter<QuranState> emit) async {
    final log = await _repo.getOrCreateDailyLog(DateTime.now());
    final surahs = [...log.quran.surahsCompleted, event.surah];
    await _repo.updateQuran(
      date: DateTime.now(),
      surahsCompleted: surahs,
    );
    add(const LoadQuran());
  }
}
