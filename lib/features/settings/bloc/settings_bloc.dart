import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import '../../../core/services/notification_service.dart';
import '../../../data/models/other_models.dart';
import '../../../data/repositories/app_repository.dart';

part 'settings_event.dart';
part 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc(this._repo, this._notifications) : super(const SettingsState()) {
    on<LoadSettings>(_onLoad);
    on<UpdateLocation>(_onLocation);
    on<SetQuranGoal>(_onQuranGoal);
    on<ToggleNotifications>(_onNotifications);
    on<CompleteOnboarding>(_onOnboarding);
  }

  final AppRepository _repo;
  final NotificationService _notifications;

  Future<void> _onLoad(LoadSettings event, Emitter<SettingsState> emit) async {
    final settings = await _repo.getSettings();
    emit(SettingsState(settings: settings));
  }

  Future<void> _onLocation(
    UpdateLocation event,
    Emitter<SettingsState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        emit(state.copyWith(
          isLoading: false,
          error: 'Location permission denied',
        ));
        return;
      }
      final position = await Geolocator.getCurrentPosition();
      final settings = await _repo.getSettings();
      final updated = settings.copyWith(
        latitude: position.latitude,
        longitude: position.longitude,
        city: event.city ?? 'Your Location',
      );
      await _repo.saveSettings(updated);
      emit(SettingsState(settings: updated));
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  Future<void> _onQuranGoal(SetQuranGoal event, Emitter<SettingsState> emit) async {
    final settings = await _repo.getSettings();
    final updated = settings.copyWith(quranDailyGoalPages: event.pages);
    await _repo.saveSettings(updated);
    emit(SettingsState(settings: updated));
  }

  Future<void> _onNotifications(
    ToggleNotifications event,
    Emitter<SettingsState> emit,
  ) async {
    final settings = await _repo.getSettings();
    final updated = settings.copyWith(notificationsEnabled: event.enabled);
    await _repo.saveSettings(updated);
    if (event.enabled) {
      await _notifications.scheduleDaily(
        id: 1,
        title: 'Quran Reminder',
        body: 'Take a moment to read Quran today.',
        hour: 18,
        minute: 0,
      );
      await _notifications.scheduleDaily(
        id: 2,
        title: 'Night Reflection',
        body: 'Reflect on your day before sleeping.',
        hour: 22,
        minute: 30,
      );
      await _notifications.scheduleDaily(
        id: 3,
        title: 'Daily Motivation',
        body: 'Start your day with intention and taqwa.',
        hour: 7,
        minute: 0,
      );
    }
    emit(SettingsState(settings: updated));
  }

  Future<void> _onOnboarding(
    CompleteOnboarding event,
    Emitter<SettingsState> emit,
  ) async {
    final settings = await _repo.getSettings();
    final updated = settings.copyWith(onboardingComplete: true);
    await _repo.saveSettings(updated);
    emit(SettingsState(settings: updated));
  }
}
