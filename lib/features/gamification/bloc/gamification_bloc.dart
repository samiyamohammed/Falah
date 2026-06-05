import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/other_models.dart';
import '../../../data/repositories/app_repository.dart';

part 'gamification_event.dart';
part 'gamification_state.dart';

class GamificationBloc extends Bloc<GamificationEvent, GamificationState> {
  GamificationBloc(this._repo) : super(const GamificationState()) {
    on<LoadGamification>(_onLoad);
  }

  final AppRepository _repo;

  Future<void> _onLoad(
    LoadGamification event,
    Emitter<GamificationState> emit,
  ) async {
    final achievements = await _repo.getAchievements();
    final profile = await _repo.getConsistencyProfile();
    emit(GamificationState(
      achievements: achievements,
      consistencyLevel: profile.consistencyLevel,
      totalXp: profile.totalXp,
    ));
  }
}
