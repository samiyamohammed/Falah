part of 'reflection_bloc.dart';

abstract class ReflectionEvent extends Equatable {
  const ReflectionEvent();
  @override
  List<Object?> get props => [];
}

class LoadReflection extends ReflectionEvent {}

class SaveReflection extends ReflectionEvent {
  const SaveReflection({
    required this.allPrayersDone,
    required this.quranRead,
    this.bestDeed,
    this.improveTomorrow,
  });

  final bool allPrayersDone;
  final bool quranRead;
  final String? bestDeed;
  final String? improveTomorrow;

  @override
  List<Object?> get props =>
      [allPrayersDone, quranRead, bestDeed, improveTomorrow];
}

class LoadJournal extends ReflectionEvent {}
