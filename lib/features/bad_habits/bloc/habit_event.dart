part of 'habit_bloc.dart';

abstract class HabitEvent extends Equatable {
  const HabitEvent();
  @override
  List<Object?> get props => [];
}

class LoadHabits extends HabitEvent {
  const LoadHabits();
}

class LoadHabitDetail extends HabitEvent {
  const LoadHabitDetail({required this.habitId, this.month});
  final String habitId;
  final DateTime? month;
  @override
  List<Object?> get props => [habitId, month];
}

class ChangeHabitMonth extends HabitEvent {
  const ChangeHabitMonth({required this.habitId, required this.month});
  final String habitId;
  final DateTime month;
  @override
  List<Object?> get props => [habitId, month];
}

class SetHabitDay extends HabitEvent {
  const SetHabitDay({
    required this.habitId,
    required this.date,
    required this.status,
    this.notes,
  });

  final String habitId;
  final DateTime date;
  final HabitDayStatus status;
  final String? notes;

  @override
  List<Object?> get props => [habitId, date, status, notes];
}

class CreateHabit extends HabitEvent {
  const CreateHabit(this.name);
  final String name;
  @override
  List<Object?> get props => [name];
}

class ClearHabitFeedback extends HabitEvent {
  const ClearHabitFeedback();
}

class RecordRelapse extends HabitEvent {
  const RecordRelapse({required this.habitId, this.notes});
  final String habitId;
  final String? notes;
  @override
  List<Object?> get props => [habitId, notes];
}
