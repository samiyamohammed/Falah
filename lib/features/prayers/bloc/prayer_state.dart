part of 'prayer_bloc.dart';

class PrayerState extends Equatable {
  const PrayerState({
    this.isLoading = false,
    this.dailyLog,
    this.streak = 0,
    this.monthlyRate = 0,
    this.heatmap = const [],
    this.periodStatus = PeriodStatus.inactive,
  });

  final bool isLoading;
  final DailyLog? dailyLog;
  final int streak;
  final double monthlyRate;
  final List<DailyLog> heatmap;
  final PeriodStatus periodStatus;

  bool get isOnPeriod => periodStatus.isOnPeriod;

  PrayerState copyWith({
    bool? isLoading,
    DailyLog? dailyLog,
    int? streak,
    double? monthlyRate,
    List<DailyLog>? heatmap,
    PeriodStatus? periodStatus,
  }) {
    return PrayerState(
      isLoading: isLoading ?? this.isLoading,
      dailyLog: dailyLog ?? this.dailyLog,
      streak: streak ?? this.streak,
      monthlyRate: monthlyRate ?? this.monthlyRate,
      heatmap: heatmap ?? this.heatmap,
      periodStatus: periodStatus ?? this.periodStatus,
    );
  }

  @override
  List<Object?> get props =>
      [isLoading, dailyLog, streak, monthlyRate, heatmap, periodStatus];
}
