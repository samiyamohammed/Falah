part of 'fasting_bloc.dart';

abstract class FastingEvent extends Equatable {
  const FastingEvent();
  @override
  List<Object?> get props => [];
}

class LoadFasting extends FastingEvent {}

class UpdateFasting extends FastingEvent {
  const UpdateFasting({
    required this.fasted,
    required this.type,
    this.notes,
  });

  final bool fasted;
  final FastingType type;
  final String? notes;

  @override
  List<Object?> get props => [fasted, type, notes];
}

class SetFastingQadhaOwed extends FastingEvent {
  const SetFastingQadhaOwed({
    required this.days,
    this.ramadanYear,
    this.notes,
  });

  final int days;
  final int? ramadanYear;
  final String? notes;

  @override
  List<Object?> get props => [days, ramadanYear, notes];
}

class MarkFastingQadhaComplete extends FastingEvent {
  const MarkFastingQadhaComplete({this.notes});
  final String? notes;
  @override
  List<Object?> get props => [notes];
}
