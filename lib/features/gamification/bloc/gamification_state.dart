part of 'gamification_bloc.dart';

class GamificationState extends Equatable {
  const GamificationState({
    this.achievements = const [],
    this.consistencyLevel = 1,
    this.totalXp = 0,
  });

  final List<Achievement> achievements;
  final int consistencyLevel;
  final int totalXp;

  @override
  List<Object?> get props => [achievements, consistencyLevel, totalXp];
}
