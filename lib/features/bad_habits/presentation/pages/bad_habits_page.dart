import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/habit_motivation.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/habit_week_strip.dart';
import '../../../../core/widgets/staggered_item.dart';
import '../../../../data/models/bad_habit.dart';
import '../../../../injection.dart';
import '../../bloc/habit_bloc.dart';

class BadHabitsPage extends StatelessWidget {
  const BadHabitsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<HabitBloc>()..add(const LoadHabits()),
      child: const _HabitsView(),
    );
  }
}

class _HabitsView extends StatelessWidget {
  const _HabitsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Break Free'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => _showAddDialog(context),
          ),
        ],
      ),
      body: BlocBuilder<HabitBloc, HabitState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.summaries.isEmpty) {
            return _EmptyState(onAdd: () => _showAddDialog(context));
          }

          return RefreshIndicator(
            onRefresh: () async {
              context.read<HabitBloc>().add(const LoadHabits());
            },
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                GlassCard(
                  child: Row(
                    children: [
                      Icon(Icons.favorite, color: AppColors.emerald, size: 32)
                          .animate(onPlay: (c) => c.repeat(reverse: true))
                          .scale(
                            begin: const Offset(1, 1),
                            end: const Offset(1.1, 1.1),
                            duration: 1500.ms,
                          ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          'Track each day honestly. Every green day is a step toward the person Allah wants you to become.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(),
                const SizedBox(height: 20),
                ...state.summaries.asMap().entries.map((entry) {
                  return StaggeredItem(
                    index: entry.key,
                    child: _HabitCard(
                      summary: entry.value,
                      onTap: () => context.push('/habits/${entry.value.habit.id}'),
                    ),
                  );
                }),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('New Habit'),
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('What do you want to quit?'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'e.g. Music, backbiting, late-night scrolling',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                context.read<HabitBloc>().add(CreateHabit(controller.text.trim()));
              }
              Navigator.pop(ctx);
            },
            child: const Text('Start Journey'),
          ),
        ],
      ),
    );
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({required this.summary, required this.onTap});

  final HabitSummary summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final habit = summary.habit;
    final hasStreak = habit.currentStreak > 0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: hasStreak
                    ? [
                        AppColors.emerald.withValues(alpha: 0.08),
                        AppColors.gold.withValues(alpha: 0.05),
                      ]
                    : [
                        Theme.of(context).cardColor,
                        Theme.of(context).cardColor,
                      ],
              ),
              border: Border.all(
                color: hasStreak
                    ? AppColors.emerald.withValues(alpha: 0.25)
                    : Theme.of(context).dividerColor.withValues(alpha: 0.3),
              ),
              boxShadow: hasStreak
                  ? [
                      BoxShadow(
                        color: AppColors.emerald.withValues(alpha: 0.12),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          habit.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (hasStreak)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.gold.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.local_fire_department,
                                size: 16,
                                color: AppColors.gold,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${habit.currentStreak}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.goldMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.chevron_right,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    HabitMotivation.listSubtitle(
                      habit.currentStreak,
                      summary.monthCleanRate,
                    ),
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 14),
                  HabitWeekStrip(days: summary.recentDays),
                  const SizedBox(height: 10),
                  Text(
                    summary.encouragement,
                    style: TextStyle(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                      color: hasStreak
                          ? AppColors.emeraldDark
                          : AppColors.textSecondary,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shield_moon, size: 72, color: AppColors.emerald.withValues(alpha: 0.5))
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .fadeIn()
                .scale(
                  begin: const Offset(0.9, 0.9),
                  end: const Offset(1, 1),
                  duration: 2000.ms,
                ),
            const SizedBox(height: 24),
            const Text(
              'Start Your Journey',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              'Add a habit you want to leave for the sake of Allah. '
              'Track each day on your calendar — no judgment, only growth.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, height: 1.5),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add First Habit'),
            ),
          ],
        ),
      ),
    );
  }
}
