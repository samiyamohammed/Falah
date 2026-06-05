import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/app_repository.dart';

class ThemeCubit extends Cubit<bool> {
  ThemeCubit(this._repo) : super(true) {
    _load();
  }

  final AppRepository _repo;

  Future<void> _load() async {
    final settings = await _repo.getSettings();
    emit(settings.darkMode);
  }

  Future<void> toggle() async {
    final settings = await _repo.getSettings();
    final updated = settings.copyWith(darkMode: !settings.darkMode);
    await _repo.saveSettings(updated);
    emit(updated.darkMode);
  }
}
