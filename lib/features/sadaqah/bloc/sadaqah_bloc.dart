import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../data/models/other_models.dart';
import '../../../data/repositories/app_repository.dart';

part 'sadaqah_event.dart';
part 'sadaqah_state.dart';

class SadaqahBloc extends Bloc<SadaqahEvent, SadaqahState> {
  SadaqahBloc(this._repo) : super(const SadaqahState()) {
    on<LoadSadaqah>(_onLoad);
    on<AddSadaqahEntry>(_onAdd);
  }

  final AppRepository _repo;

  Future<void> _onLoad(LoadSadaqah event, Emitter<SadaqahState> emit) async {
    final logs = await _repo.getSadaqahLogs();
    emit(SadaqahState(logs: logs));
  }

  Future<void> _onAdd(AddSadaqahEntry event, Emitter<SadaqahState> emit) async {
    await _repo.addSadaqah(
      SadaqahLog(
        id: const Uuid().v4(),
        date: DateTime.now(),
        amount: event.amount,
        description: event.description,
      ),
    );
    add(const LoadSadaqah());
  }
}
