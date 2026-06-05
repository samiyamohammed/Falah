part of 'qadha_bloc.dart';

class QadhaState extends Equatable {
  const QadhaState({this.debts = const []});

  final List<QadhaDebt> debts;

  @override
  List<Object?> get props => [debts];
}
