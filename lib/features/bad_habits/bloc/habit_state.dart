part of 'habit_bloc.dart';

enum HabitFeedbackTone { success, setback }

class HabitFeedback extends Equatable {
  const HabitFeedback({required this.message, required this.tone});
  final String message;
  final HabitFeedbackTone tone;
  @override
  List<Object?> get props => [message, tone];
}

class HabitDetailState extends Equatable {
  const HabitDetailState({
    required this.habit,
    required this.dayLogs,
    required this.visibleMonth,
    this.monthCleanRate = 0,
    this.monthCleanCount = 0,
    this.monthFailedCount = 0,
  });

  final BadHabit habit;
  final Map<String, HabitDayLog> dayLogs;
  final DateTime visibleMonth;
  final double monthCleanRate;
  final int monthCleanCount;
  final int monthFailedCount;

  @override
  List<Object?> get props => [
        habit,
        dayLogs,
        visibleMonth,
        monthCleanRate,
        monthCleanCount,
        monthFailedCount,
      ];
}

class HabitState extends Equatable {
  const HabitState({
    this.isLoading = false,
    this.isLoadingDetail = false,
    this.summaries = const [],
    this.detail,
    this.feedback,
  });

  final bool isLoading;
  final bool isLoadingDetail;
  final List<HabitSummary> summaries;
  final HabitDetailState? detail;
  final HabitFeedback? feedback;

  HabitState copyWith({
    bool? isLoading,
    bool? isLoadingDetail,
    List<HabitSummary>? summaries,
    HabitDetailState? detail,
    HabitFeedback? feedback,
    bool clearFeedback = false,
  }) {
    return HabitState(
      isLoading: isLoading ?? this.isLoading,
      isLoadingDetail: isLoadingDetail ?? this.isLoadingDetail,
      summaries: summaries ?? this.summaries,
      detail: detail ?? this.detail,
      feedback: clearFeedback ? null : feedback ?? this.feedback,
    );
  }

  @override
  List<Object?> get props =>
      [isLoading, isLoadingDetail, summaries, detail, feedback];
}
