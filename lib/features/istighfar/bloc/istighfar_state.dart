part of 'istighfar_bloc.dart';

class IstighfarState extends Equatable {
  const IstighfarState({this.count = 0});

  final int count;

  @override
  List<Object?> get props => [count];
}
