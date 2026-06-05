import 'package:get_it/get_it.dart';
import 'core/services/notification_service.dart';
import 'data/local/storage_service.dart';
import 'data/repositories/app_repository.dart';
import 'features/dashboard/bloc/dashboard_bloc.dart';
import 'features/prayers/bloc/prayer_bloc.dart';
import 'features/quran/bloc/quran_bloc.dart';
import 'features/dhikr/bloc/dhikr_bloc.dart';
import 'features/bad_habits/bloc/habit_bloc.dart';
import 'features/reflection/bloc/reflection_bloc.dart';
import 'features/statistics/bloc/statistics_bloc.dart';
import 'features/fasting/bloc/fasting_bloc.dart';
import 'features/sadaqah/bloc/sadaqah_bloc.dart';
import 'features/qadha/bloc/qadha_bloc.dart';
import 'features/istighfar/bloc/istighfar_bloc.dart';
import 'features/goals_jannah/bloc/jannah_goals_bloc.dart';
import 'features/gamification/bloc/gamification_bloc.dart';
import 'features/period/bloc/period_bloc.dart';
import 'features/settings/bloc/settings_bloc.dart';
import 'features/theme/theme_cubit.dart';

final sl = GetIt.instance;

Future<void> configureDependencies() async {
  final storage = StorageService();
  await storage.init();
  sl.registerSingleton<StorageService>(storage);

  final notifications = NotificationService();
  await notifications.init();
  sl.registerSingleton<NotificationService>(notifications);

  final repository = AppRepository(storage);
  await repository.loadMotivationAsset();
  await repository.seedDefaultHabits();
  sl.registerSingleton<AppRepository>(repository);

  sl.registerFactory(() => ThemeCubit(repository));
  sl.registerFactory(() => SettingsBloc(repository, notifications));
  sl.registerFactory(() => DashboardBloc(repository));
  sl.registerFactory(() => PrayerBloc(repository));
  sl.registerFactory(() => QuranBloc(repository));
  sl.registerFactory(() => DhikrBloc(repository));
  sl.registerFactory(() => HabitBloc(repository));
  sl.registerFactory(() => ReflectionBloc(repository));
  sl.registerFactory(() => StatisticsBloc(repository));
  sl.registerFactory(() => FastingBloc(repository));
  sl.registerFactory(() => SadaqahBloc(repository));
  sl.registerFactory(() => QadhaBloc(repository));
  sl.registerFactory(() => IstighfarBloc(repository));
  sl.registerFactory(() => JannahGoalsBloc(repository));
  sl.registerFactory(() => GamificationBloc(repository));
  sl.registerFactory(() => PeriodBloc(repository));
}
