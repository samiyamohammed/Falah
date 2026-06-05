part of 'quran_bloc.dart';

class QuranState extends Equatable {
  const QuranState({
    this.isLoading = false,
    this.dailyLog,
    this.streak = 0,
  });

  final bool isLoading;
  final DailyLog? dailyLog;
  final int streak;

  QuranState copyWith({
    bool? isLoading,
    DailyLog? dailyLog,
    int? streak,
  }) {
    return QuranState(
      isLoading: isLoading ?? this.isLoading,
      dailyLog: dailyLog ?? this.dailyLog,
      streak: streak ?? this.streak,
    );
  }

  @override
  List<Object?> get props => [isLoading, dailyLog, streak];
}
