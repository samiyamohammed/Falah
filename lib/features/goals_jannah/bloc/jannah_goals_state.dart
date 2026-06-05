part of 'jannah_goals_bloc.dart';

class JannahGoalsState extends Equatable {
  const JannahGoalsState({this.goals = const []});

  final List<JannahGoal> goals;

  @override
  List<Object?> get props => [goals];
}
