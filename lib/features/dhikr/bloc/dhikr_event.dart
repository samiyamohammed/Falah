part of 'dhikr_bloc.dart';

abstract class DhikrEvent extends Equatable {
  const DhikrEvent();
  @override
  List<Object?> get props => [];
}

class LoadDhikr extends DhikrEvent {
  const LoadDhikr();
}

class ToggleMorningAdhkar extends DhikrEvent {
  const ToggleMorningAdhkar(this.value);
  final bool value;
  @override
  List<Object?> get props => [value];
}

class ToggleEveningAdhkar extends DhikrEvent {
  const ToggleEveningAdhkar(this.value);
  final bool value;
  @override
  List<Object?> get props => [value];
}

class IncrementDhikr extends DhikrEvent {
  const IncrementDhikr();
}
