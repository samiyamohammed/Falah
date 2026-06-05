import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/staggered_item.dart';
import '../../../../core/widgets/period_banner.dart';
import '../../../../core/widgets/progress_ring.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/streak_chip.dart';
import '../../../../core/widgets/taqwa_score_badge.dart';
import '../../../../core/widgets/trend_chart.dart';
import '../../../../injection.dart';
import '../../../theme/theme_cubit.dart';
import '../../bloc/dashboard_bloc.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<DashboardBloc>()..add(LoadDashboard()),
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Row(
          children: [
            const AppLogo(size: 32, borderRadius: 8, showShadow: false),
            const SizedBox(width: 10),
            const Text('Falah'),
          ],
        ),
        actions: [
          BlocBuilder<ThemeCubit, bool>(
            builder: (context, isDark) {
              return IconButton(
                icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
                onPressed: () => context.read<ThemeCubit>().toggle(),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: BlocBuilder<DashboardBloc, DashboardState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return RefreshIndicator(
            onRefresh: () async {
              context.read<DashboardBloc>().add(RefreshDashboard());
            },
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  children: [
                    StreakChip(
                      label: 'Consistency Level ${state.consistencyLevel}',
                      icon: Icons.auto_awesome,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (state.isOnPeriod) ...[
                  PeriodBanner(day: state.periodStatus.currentDay),
                  const SizedBox(height: 16),
                ],
                Center(
                  child: ProgressRing(progress: state.progressPercent),
                ).animate().fadeIn().scale(),
                const SizedBox(height: 16),
                _ProgressItems(
                  items: state.todayItems,
                  isOnPeriod: state.isOnPeriod,
                ),
                const SizedBox(height: 24),
                if (state.motivation != null) ...[
                  const SectionHeader(title: "Today's Motivation"),
                  StaggeredItem(
                    index: 1,
                    child: GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '"${state.motivation!.verseText}"',
                          style: const TextStyle(
                            fontSize: 16,
                            fontStyle: FontStyle.italic,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '— ${state.motivation!.verseReference}',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        const Divider(height: 24),
                        Text(
                          state.motivation!.hadithText,
                          style: const TextStyle(fontSize: 14, height: 1.4),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '— ${state.motivation!.hadithReference}',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ),
                ],
                const SizedBox(height: 24),
                StaggeredItem(
                  index: 2,
                  child: TaqwaScoreBadge(score: state.todayScore),
                ),
                const SizedBox(height: 12),
                StaggeredItem(
                  index: 3,
                  child: GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Accountability Scores',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _ScoreChip(label: 'Weekly', score: state.weeklyScore),
                          const SizedBox(width: 8),
                          _ScoreChip(label: 'Monthly', score: state.monthlyScore),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        '7-Day Trend',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      TrendChart(data: state.weeklyTrend),
                    ],
                  ),
                ),
                ),
                const SizedBox(height: 24),
                const SectionHeader(title: 'Quick Actions'),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _ActionChip(
                      label: 'Prayers',
                      icon: Icons.mosque,
                      onTap: () => context.push('/prayers'),
                    ),
                    _ActionChip(
                      label: 'Quran',
                      icon: Icons.menu_book,
                      onTap: () => context.push('/quran'),
                    ),
                    _ActionChip(
                      label: 'Reflect',
                      icon: Icons.nightlight,
                      onTap: () => context.push('/reflection'),
                    ),
                    _ActionChip(
                      label: 'Habits',
                      icon: Icons.shield,
                      onTap: () => context.push('/habits'),
                    ),
                    _ActionChip(
                      label: 'Period',
                      icon: Icons.spa_outlined,
                      onTap: () => context.push('/period'),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ProgressItems extends StatelessWidget {
  const _ProgressItems({
    required this.items,
    this.isOnPeriod = false,
  });

  final Map<String, bool> items;
  final bool isOnPeriod;

  static const _prayerKeys = {'fajr', 'dhuhr', 'asr', 'maghrib', 'isha'};

  @override
  Widget build(BuildContext context) {
    final labels = {
      'fajr': 'Fajr',
      'dhuhr': 'Dhuhr',
      'asr': 'Asr',
      'maghrib': 'Maghrib',
      'isha': 'Isha',
      'quran': 'Quran',
      'dhikr': 'Dhikr',
    };

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      runSpacing: 8,
      children: labels.entries.map((e) {
        final done = items[e.key] ?? false;
        final exempt = isOnPeriod && _prayerKeys.contains(e.key);
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              e.value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 4),
            if (exempt)
              Icon(
                Icons.spa_outlined,
                size: 18,
                color: PeriodBanner.periodColor,
              )
            else
              Icon(
                done ? Icons.check_circle : Icons.cancel_outlined,
                size: 18,
                color: done ? AppColors.success : AppColors.textSecondary,
              ),
          ],
        );
      }).toList(),
    );
  }
}

class _ScoreChip extends StatelessWidget {
  const _ScoreChip({required this.label, required this.score});

  final String label;
  final int score;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.emerald.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 12)),
            Text(
              '$score',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.emerald,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  const _ActionChip({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 18, color: AppColors.emerald),
      label: Text(label),
      onPressed: onTap,
    );
  }
}
