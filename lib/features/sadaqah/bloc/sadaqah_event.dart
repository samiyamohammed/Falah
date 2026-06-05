part of 'sadaqah_bloc.dart';

abstract class SadaqahEvent extends Equatable {
  const SadaqahEvent();
  @override
  List<Object?> get props => [];
}

class LoadSadaqah extends SadaqahEvent {
  const LoadSadaqah();
}

class AddSadaqahEntry extends SadaqahEvent {
  const AddSadaqahEntry({this.amount = 0, this.description});
  final double amount;
  final String? description;
  @override
  List<Object?> get props => [amount, description];
}
