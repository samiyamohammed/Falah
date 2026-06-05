part of 'reflection_bloc.dart';

class ReflectionState extends Equatable {
  const ReflectionState({
    this.todayEntry,
    this.journal = const [],
    this.saved = false,
  });

  final ReflectionEntry? todayEntry;
  final List<ReflectionEntry> journal;
  final bool saved;

  ReflectionState copyWith({
    ReflectionEntry? todayEntry,
    List<ReflectionEntry>? journal,
    bool? saved,
  }) {
    return ReflectionState(
      todayEntry: todayEntry ?? this.todayEntry,
      journal: journal ?? this.journal,
      saved: saved ?? this.saved,
    );
  }

  @override
  List<Object?> get props => [todayEntry, journal, saved];
}
