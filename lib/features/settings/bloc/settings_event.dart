part of 'settings_bloc.dart';

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();
  @override
  List<Object?> get props => [];
}

class LoadSettings extends SettingsEvent {}

class UpdateLocation extends SettingsEvent {
  const UpdateLocation({this.city});
  final String? city;
  @override
  List<Object?> get props => [city];
}

class SetQuranGoal extends SettingsEvent {
  const SetQuranGoal(this.pages);
  final int pages;
  @override
  List<Object?> get props => [pages];
}

class ToggleNotifications extends SettingsEvent {
  const ToggleNotifications(this.enabled);
  final bool enabled;
  @override
  List<Object?> get props => [enabled];
}

class CompleteOnboarding extends SettingsEvent {}
