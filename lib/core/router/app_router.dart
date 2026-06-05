import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/bad_habits/presentation/pages/bad_habits_page.dart';
import '../../features/bad_habits/presentation/pages/habit_detail_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/dhikr/presentation/pages/dhikr_page.dart';
import '../../features/fasting/presentation/pages/fasting_page.dart';
import '../../features/gamification/presentation/pages/achievements_page.dart';
import '../../features/goals_jannah/presentation/pages/jannah_goals_page.dart';
import '../../features/istighfar/presentation/pages/istighfar_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/period/presentation/pages/period_tracker_page.dart';
import '../../features/prayers/presentation/pages/prayer_tracking_page.dart';
import '../../features/qadha/presentation/pages/qadha_page.dart';
import '../../features/quran/presentation/pages/quran_tracking_page.dart';
import '../../features/reflection/presentation/pages/reflection_page.dart';
import '../../features/sadaqah/presentation/pages/sadaqah_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/shell/main_shell.dart';
import '../../features/statistics/presentation/pages/statistics_page.dart';
import '../../features/track/presentation/pages/track_hub_page.dart';
import '../../features/worship/presentation/pages/worship_hub_page.dart';
import '../../features/more/presentation/pages/more_page.dart';

class AppRouter {
  static final _rootKey = GlobalKey<NavigatorState>();

  static GoRouter create({required bool onboardingComplete}) {
    return GoRouter(
      navigatorKey: _rootKey,
      initialLocation: onboardingComplete ? '/' : '/onboarding',
      routes: [
        GoRoute(
          path: '/onboarding',
          builder: (_, __) => const OnboardingPage(),
        ),
        ShellRoute(
          builder: (_, __, child) => MainShell(child: child),
          routes: [
            GoRoute(
              path: '/',
              builder: (_, __) => const DashboardPage(),
            ),
            GoRoute(
              path: '/worship',
              builder: (_, __) => const WorshipHubPage(),
            ),
            GoRoute(
              path: '/track',
              builder: (_, __) => const TrackHubPage(),
            ),
            GoRoute(
              path: '/stats',
              builder: (_, __) => const StatisticsPage(),
            ),
            GoRoute(
              path: '/more',
              builder: (_, __) => const MorePage(),
            ),
          ],
        ),
        GoRoute(
          path: '/prayers',
          builder: (_, __) => const PrayerTrackingPage(),
        ),
        GoRoute(
          path: '/quran',
          builder: (_, __) => const QuranTrackingPage(),
        ),
        GoRoute(
          path: '/dhikr',
          builder: (_, __) => const DhikrPage(),
        ),
        GoRoute(
          path: '/period',
          builder: (_, __) => const PeriodTrackerPage(),
        ),
        GoRoute(
          path: '/habits',
          builder: (_, __) => const BadHabitsPage(),
        ),
        GoRoute(
          path: '/habits/:id',
          builder: (_, state) => HabitDetailPage(
            habitId: state.pathParameters['id']!,
          ),
        ),
        GoRoute(
          path: '/reflection',
          builder: (_, __) => const ReflectionPage(),
        ),
        GoRoute(
          path: '/qadha',
          builder: (_, __) => const QadhaPage(),
        ),
        GoRoute(
          path: '/fasting',
          builder: (_, __) => const FastingPage(),
        ),
        GoRoute(
          path: '/sadaqah',
          builder: (_, __) => const SadaqahPage(),
        ),
        GoRoute(
          path: '/istighfar',
          builder: (_, __) => const IstighfarPage(),
        ),
        GoRoute(
          path: '/goals',
          builder: (_, __) => const JannahGoalsPage(),
        ),
        GoRoute(
          path: '/achievements',
          builder: (_, __) => const AchievementsPage(),
        ),
        GoRoute(
          path: '/settings',
          builder: (_, __) => const SettingsPage(),
        ),
      ],
    );
  }
}
