part of 'quran_bloc.dart';

abstract class QuranEvent extends Equatable {
  const QuranEvent();
  @override
  List<Object?> get props => [];
}

class LoadQuran extends QuranEvent {
  const LoadQuran();
}

class SetQuranGoal extends QuranEvent {
  const SetQuranGoal(this.pages);
  final int pages;
  @override
  List<Object?> get props => [pages];
}

class AddQuranPages extends QuranEvent {
  const AddQuranPages(this.pages);
  final int pages;
  @override
  List<Object?> get props => [pages];
}

class AddSurah extends QuranEvent {
  const AddSurah(this.surah);
  final String surah;
  @override
  List<Object?> get props => [surah];
}
