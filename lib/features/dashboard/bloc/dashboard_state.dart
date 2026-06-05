part of 'dashboard_bloc.dart';

class DashboardState extends Equatable {
  const DashboardState({
    this.isLoading = false,
    this.dailyLog,
    this.motivation,
    this.todayScore = 0,
    this.weeklyScore = 0,
    this.monthlyScore = 0,
    this.weeklyTrend = const [],
    this.progressPercent = 0,
    this.todayItems = const {},
    this.consistencyLevel = 1,
    this.periodStatus = PeriodStatus.inactive,
  });

  final bool isLoading;
  final DailyLog? dailyLog;
  final MotivationContent? motivation;
  final int todayScore;
  final int weeklyScore;
  final int monthlyScore;
  final List<int> weeklyTrend;
  final double progressPercent;
  final Map<String, bool> todayItems;
  final int consistencyLevel;
  final PeriodStatus periodStatus;

  bool get isOnPeriod => periodStatus.isOnPeriod;

  DashboardState copyWith({
    bool? isLoading,
    DailyLog? dailyLog,
    MotivationContent? motivation,
    int? todayScore,
    int? weeklyScore,
    int? monthlyScore,
    List<int>? weeklyTrend,
    double? progressPercent,
    Map<String, bool>? todayItems,
    int? consistencyLevel,
    PeriodStatus? periodStatus,
  }) {
    return DashboardState(
      isLoading: isLoading ?? this.isLoading,
      dailyLog: dailyLog ?? this.dailyLog,
      motivation: motivation ?? this.motivation,
      todayScore: todayScore ?? this.todayScore,
      weeklyScore: weeklyScore ?? this.weeklyScore,
      monthlyScore: monthlyScore ?? this.monthlyScore,
      weeklyTrend: weeklyTrend ?? this.weeklyTrend,
      progressPercent: progressPercent ?? this.progressPercent,
      todayItems: todayItems ?? this.todayItems,
      consistencyLevel: consistencyLevel ?? this.consistencyLevel,
      periodStatus: periodStatus ?? this.periodStatus,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        dailyLog,
        motivation,
        todayScore,
        weeklyScore,
        monthlyScore,
        weeklyTrend,
        progressPercent,
        todayItems,
        consistencyLevel,
        periodStatus,
      ];
}
