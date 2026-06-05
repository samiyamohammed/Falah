part of 'prayer_bloc.dart';

abstract class PrayerEvent extends Equatable {
  const PrayerEvent();
  @override
  List<Object?> get props => [];
}

class LoadPrayers extends PrayerEvent {
  const LoadPrayers();
}

class TogglePrayerCompleted extends PrayerEvent {
  const TogglePrayerCompleted(this.name, this.value);
  final PrayerName name;
  final bool value;
  @override
  List<Object?> get props => [name, value];
}

class TogglePrayerOnTime extends PrayerEvent {
  const TogglePrayerOnTime(this.name, this.value);
  final PrayerName name;
  final bool value;
  @override
  List<Object?> get props => [name, value];
}

class TogglePrayerCongregation extends PrayerEvent {
  const TogglePrayerCongregation(this.name, this.value);
  final PrayerName name;
  final bool value;
  @override
  List<Object?> get props => [name, value];
}
