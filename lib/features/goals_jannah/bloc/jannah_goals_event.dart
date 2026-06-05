part of 'jannah_goals_bloc.dart';

abstract class JannahGoalsEvent extends Equatable {
  const JannahGoalsEvent();
  @override
  List<Object?> get props => [];
}

class LoadJannahGoals extends JannahGoalsEvent {
  const LoadJannahGoals();
}

class CreateJannahGoal extends JannahGoalsEvent {
  const CreateJannahGoal({
    required this.title,
    this.description,
    this.targetValue = 100,
    this.category = GoalCategory.worship,
  });

  final String title;
  final String? description;
  final int targetValue;
  final GoalCategory category;

  @override
  List<Object?> get props => [title, description, targetValue, category];
}

class UpdateGoalProgress extends JannahGoalsEvent {
  const UpdateGoalProgress({required this.goalId, required this.increment});
  final String goalId;
  final int increment;
  @override
  List<Object?> get props => [goalId, increment];
}
