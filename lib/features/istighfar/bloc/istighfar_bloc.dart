import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/app_repository.dart';

part 'istighfar_event.dart';
part 'istighfar_state.dart';

class IstighfarBloc extends Bloc<IstighfarEvent, IstighfarState> {
  IstighfarBloc(this._repo) : super(const IstighfarState()) {
    on<LoadIstighfar>(_onLoad);
    on<IncrementIstighfar>(_onIncrement);
  }

  final AppRepository _repo;

  Future<void> _onLoad(LoadIstighfar event, Emitter<IstighfarState> emit) async {
    final count = await _repo.getIstighfarCount(DateTime.now());
    emit(IstighfarState(count: count));
  }

  Future<void> _onIncrement(
    IncrementIstighfar event,
    Emitter<IstighfarState> emit,
  ) async {
    final count = await _repo.incrementIstighfar(DateTime.now());
    emit(IstighfarState(count: count));
  }
}
