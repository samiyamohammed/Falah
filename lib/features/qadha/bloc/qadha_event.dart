part of 'qadha_bloc.dart';

abstract class QadhaEvent extends Equatable {
  const QadhaEvent();
  @override
  List<Object?> get props => [];
}

class LoadQadha extends QadhaEvent {
  const LoadQadha();
}

class AddQadhaDebt extends QadhaEvent {
  const AddQadhaDebt({
    required this.prayer,
    required this.count,
    this.reason,
  });

  final PrayerName prayer;
  final int count;
  final String? reason;

  @override
  List<Object?> get props => [prayer, count, reason];
}

class RepayQadha extends QadhaEvent {
  const RepayQadha(this.debtId);
  final String debtId;
  @override
  List<Object?> get props => [debtId];
}
