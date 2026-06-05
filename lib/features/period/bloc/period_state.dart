part of 'period_bloc.dart';

class PeriodState extends Equatable {
  const PeriodState({
    this.isLoading = false,
    this.status = PeriodStatus.inactive,
    this.cycles = const [],
    this.visibleMonth,
  });

  final bool isLoading;
  final PeriodStatus status;
  final List<PeriodCycle> cycles;
  final DateTime? visibleMonth;

  DateTime get month => visibleMonth ?? DateTime.now();

  PeriodState copyWith({
    bool? isLoading,
    PeriodStatus? status,
    List<PeriodCycle>? cycles,
    DateTime? visibleMonth,
  }) {
    return PeriodState(
      isLoading: isLoading ?? this.isLoading,
      status: status ?? this.status,
      cycles: cycles ?? this.cycles,
      visibleMonth: visibleMonth ?? this.visibleMonth,
    );
  }

  @override
  List<Object?> get props => [isLoading, status, cycles, visibleMonth];
}
