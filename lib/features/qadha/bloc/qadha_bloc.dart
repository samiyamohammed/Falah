import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/other_models.dart';
import '../../../data/repositories/app_repository.dart';

part 'qadha_event.dart';
part 'qadha_state.dart';

class QadhaBloc extends Bloc<QadhaEvent, QadhaState> {
  QadhaBloc(this._repo) : super(const QadhaState()) {
    on<LoadQadha>(_onLoad);
    on<AddQadhaDebt>(_onAdd);
    on<RepayQadha>(_onRepay);
  }

  final AppRepository _repo;

  Future<void> _onLoad(LoadQadha event, Emitter<QadhaState> emit) async {
    final debts = await _repo.getQadhaDebts();
    emit(QadhaState(debts: debts));
  }

  Future<void> _onAdd(AddQadhaDebt event, Emitter<QadhaState> emit) async {
    await _repo.addQadhaDebt(
      QadhaDebt(
        id: const Uuid().v4(),
        prayer: event.prayer,
        owedCount: event.count,
        reason: event.reason,
        createdAt: DateTime.now(),
      ),
    );
    add(const LoadQadha());
  }

  Future<void> _onRepay(RepayQadha event, Emitter<QadhaState> emit) async {
    await _repo.repayQadha(event.debtId);
    add(const LoadQadha());
  }
}
