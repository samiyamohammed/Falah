import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/settings/bloc/settings_bloc.dart';
import 'features/theme/theme_cubit.dart';
import 'injection.dart';

class TaqwaApp extends StatefulWidget {
  const TaqwaApp({super.key, required this.onboardingComplete});

  final bool onboardingComplete;

  @override
  State<TaqwaApp> createState() => _TaqwaAppState();
}

class _TaqwaAppState extends State<TaqwaApp> {
  late final GoRouter _router = AppRouter.create(
    onboardingComplete: widget.onboardingComplete,
  );

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<ThemeCubit>()),
        BlocProvider(create: (_) => sl<SettingsBloc>()..add(LoadSettings())),
      ],
      child: BlocBuilder<ThemeCubit, bool>(
        builder: (context, isDark) {
          return MaterialApp.router(
            title: 'Falah',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
            routerConfig: _router,
          );
        },
      ),
    );
  }
}
