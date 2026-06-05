part of 'dhikr_bloc.dart';

class DhikrState extends Equatable {
  const DhikrState({this.dailyLog});

  final DailyLog? dailyLog;

  @override
  List<Object?> get props => [dailyLog];
}
