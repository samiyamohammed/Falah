part of 'fasting_bloc.dart';

class FastingState extends Equatable {
  const FastingState({
    this.isLoading = false,
    this.log,
    this.qadhaProfile = const FastingQadhaProfile(),
    this.qadhaCompletions = const [],
    this.periodStatus = PeriodStatus.inactive,
  });

  final bool isLoading;
  final FastingLog? log;
  final FastingQadhaProfile qadhaProfile;
  final List<FastingQadhaCompletion> qadhaCompletions;
  final PeriodStatus periodStatus;

  bool get isOnPeriod => periodStatus.isOnPeriod;

  int get qadhaCompleted => qadhaCompletions.length;
  int get qadhaRemaining => qadhaProfile.remaining(qadhaCompleted);
  double get qadhaProgress => qadhaProfile.daysOwed == 0
      ? 0
      : (qadhaCompleted / qadhaProfile.daysOwed).clamp(0, 1);

  FastingState copyWith({
    bool? isLoading,
    FastingLog? log,
    FastingQadhaProfile? qadhaProfile,
    List<FastingQadhaCompletion>? qadhaCompletions,
    PeriodStatus? periodStatus,
  }) {
    return FastingState(
      isLoading: isLoading ?? this.isLoading,
      log: log ?? this.log,
      qadhaProfile: qadhaProfile ?? this.qadhaProfile,
      qadhaCompletions: qadhaCompletions ?? this.qadhaCompletions,
      periodStatus: periodStatus ?? this.periodStatus,
    );
  }

  @override
  List<Object?> get props =>
      [isLoading, log, qadhaProfile, qadhaCompletions, periodStatus];
}
