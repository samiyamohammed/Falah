part of 'sadaqah_bloc.dart';

class SadaqahState extends Equatable {
  const SadaqahState({this.logs = const []});

  final List<SadaqahLog> logs;

  @override
  List<Object?> get props => [logs];
}
