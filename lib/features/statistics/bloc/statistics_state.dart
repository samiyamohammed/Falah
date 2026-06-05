part of 'statistics_bloc.dart';

class StatisticsState extends Equatable {
  const StatisticsState({
    this.isLoading = false,
    this.monthLogs = const [],
    this.yearLogs = const [],
    this.prayerCompletionRate = 0,
    this.quranConsistency = 0,
    this.habitStreaks = const {},
    this.todayScore = 0,
    this.weeklyScore = 0,
    this.monthlyScore = 0,
    this.weeklyTrend = const [],
  });

  final bool isLoading;
  final List<DailyLog> monthLogs;
  final List<DailyLog> yearLogs;
  final double prayerCompletionRate;
  final double quranConsistency;
  final Map<String, int> habitStreaks;
  final int todayScore;
  final int weeklyScore;
  final int monthlyScore;
  final List<int> weeklyTrend;

  @override
  List<Object?> get props => [
        isLoading,
        monthLogs,
        yearLogs,
        prayerCompletionRate,
        quranConsistency,
        habitStreaks,
        todayScore,
        weeklyScore,
        monthlyScore,
        weeklyTrend,
      ];
}
