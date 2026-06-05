part of 'period_bloc.dart';

abstract class PeriodEvent extends Equatable {
  const PeriodEvent();
  @override
  List<Object?> get props => [];
}

class LoadPeriod extends PeriodEvent {
  const LoadPeriod();
}

class StartPeriod extends PeriodEvent {
  const StartPeriod({this.date});
  final DateTime? date;
  @override
  List<Object?> get props => [date];
}

class EndPeriod extends PeriodEvent {
  const EndPeriod({this.date});
  final DateTime? date;
  @override
  List<Object?> get props => [date];
}

class UpdatePeriodSettings extends PeriodEvent {
  const UpdatePeriodSettings(this.settings);
  final PeriodSettings settings;
  @override
  List<Object?> get props => [settings];
}
