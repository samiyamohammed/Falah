part of 'istighfar_bloc.dart';

abstract class IstighfarEvent extends Equatable {
  const IstighfarEvent();
  @override
  List<Object?> get props => [];
}

class LoadIstighfar extends IstighfarEvent {}

class IncrementIstighfar extends IstighfarEvent {}
