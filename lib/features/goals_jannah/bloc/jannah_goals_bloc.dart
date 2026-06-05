import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/other_models.dart';
import '../../../data/repositories/app_repository.dart';

part 'jannah_goals_event.dart';
part 'jannah_goals_state.dart';

class JannahGoalsBloc extends Bloc<JannahGoalsEvent, JannahGoalsState> {
  JannahGoalsBloc(this._repo) : super(const JannahGoalsState()) {
    on<LoadJannahGoals>(_onLoad);
    on<CreateJannahGoal>(_onCreate);
    on<UpdateGoalProgress>(_onProgress);
  }

  final AppRepository _repo;

  Future<void> _onLoad(
    LoadJannahGoals event,
    Emitter<JannahGoalsState> emit,
  ) async {
    final goals = await _repo.getJannahGoals();
    emit(JannahGoalsState(goals: goals));
  }

  Future<void> _onCreate(
    CreateJannahGoal event,
    Emitter<JannahGoalsState> emit,
  ) async {
    await _repo.saveJannahGoal(
      JannahGoal(
        id: const Uuid().v4(),
        title: event.title,
        description: event.description,
        targetValue: event.targetValue,
        category: event.category,
      ),
    );
    add(const LoadJannahGoals());
  }

  Future<void> _onProgress(
    UpdateGoalProgress event,
    Emitter<JannahGoalsState> emit,
  ) async {
    final goals = await _repo.getJannahGoals();
    final goal = goals.firstWhere((g) => g.id == event.goalId);
    final updated = goal.copyWith(
      currentValue: goal.currentValue + event.increment,
      isCompleted: goal.currentValue + event.increment >= goal.targetValue,
    );
    await _repo.saveJannahGoal(updated);
    add(const LoadJannahGoals());
  }
}
