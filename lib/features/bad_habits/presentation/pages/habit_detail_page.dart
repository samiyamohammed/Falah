import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/habit_motivation.dart';
import '../../../../core/widgets/feedback_banner.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/habit_calendar.dart';
import '../../../../core/widgets/progress_ring.dart';
import '../../../../data/models/bad_habit.dart';
import '../../../../data/repositories/app_repository.dart';
import '../../../../injection.dart';
import '../../bloc/habit_bloc.dart';

class HabitDetailPage extends StatelessWidget {
  const HabitDetailPage({super.key, required this.habitId});

  final String habitId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<HabitBloc>()..add(LoadHabitDetail(habitId: habitId)),
      child: _HabitDetailView(habitId: habitId),
    );
  }
}

class _HabitDetailView extends StatelessWidget {
  const _HabitDetailView({required this.habitId});

  final String habitId;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<HabitBloc, HabitState>(
      listenWhen: (p, c) => p.feedback != c.feedback && c.feedback != null,
      listener: (context, state) {
        if (state.feedback?.tone == HabitFeedbackTone.success) {
          _showSuccessPulse(context);
        }
      },
      builder: (context, state) {
        final detail = state.detail;
        if (state.isLoadingDetail || detail == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Your Journey')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final habit = detail.habit;
        final month = detail.visibleMonth;

        return Scaffold(
          appBar: AppBar(
            title: Text(habit.name),
            actions: [
              IconButton(
                icon: const Icon(Icons.info_outline),
                onPressed: () => _showLegend(context),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (state.feedback != null)
                FeedbackBanner(
                  message: state.feedback!.message,
                  tone: state.feedback!.tone == HabitFeedbackTone.success
                      ? FeedbackTone.success
                      : FeedbackTone.setback,
                  onDismiss: () =>
                      context.read<HabitBloc>().add(const ClearHabitFeedback()),
                ),
              _StreakHero(
                streak: habit.currentStreak,
                longest: habit.longestStreak,
                monthRate: detail.monthCleanRate,
              ).animate().fadeIn().scale(
                    begin: const Offset(0.95, 0.95),
                    curve: Curves.easeOutBack,
                  ),
              const SizedBox(height: 20),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      HabitMotivation.todayPrompt(),
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _TodayButton(
                            label: 'Stayed Strong',
                            icon: Icons.check_circle_rounded,
                            color: AppColors.emerald,
                            onTap: () => _logToday(
                              context,
                              HabitDayStatus.clean,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _TodayButton(
                            label: 'I Slipped',
                            icon: Icons.healing_rounded,
                            color: const Color(0xFFB45309),
                            onTap: () => _showSlipSheet(context),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  IconButton(
                    onPressed: () {
                      final prev = DateTime(month.year, month.month - 1, 1);
                      context.read<HabitBloc>().add(
                            ChangeHabitMonth(habitId: habitId, month: prev),
                          );
                    },
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: Text(
                      '${_monthName(month)} ${month.year}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: month.month >= DateTime.now().month &&
                            month.year >= DateTime.now().year
                        ? null
                        : () {
                            final next = DateTime(month.year, month.month + 1, 1);
                            context.read<HabitBloc>().add(
                                  ChangeHabitMonth(habitId: habitId, month: next),
                                );
                          },
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              HabitCalendar(
                month: month,
                dayLogs: detail.dayLogs,
                onDayTap: (date, existing) =>
                    _onDayTap(context, date, existing),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _MonthStat(
                    label: 'Clean',
                    value: '${detail.monthCleanCount}',
                    color: AppColors.emerald,
                  ),
                  _MonthStat(
                    label: 'Slipped',
                    value: '${detail.monthFailedCount}',
                    color: AppColors.errorSoft,
                  ),
                  _MonthStat(
                    label: 'Rate',
                    value: '${(detail.monthCleanRate * 100).round()}%',
                    color: AppColors.gold,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                HabitMotivation.monthCelebration(detail.monthCleanRate),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontStyle: FontStyle.italic,
                  height: 1.4,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _logToday(BuildContext context, HabitDayStatus status) {
    context.read<HabitBloc>().add(
          SetHabitDay(
            habitId: habitId,
            date: DateTime.now(),
            status: status,
          ),
        );
  }

  void _showSlipSheet(BuildContext context) {
    final notes = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Seek Tawbah',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              HabitMotivation.failureMessage(),
              style: TextStyle(color: AppColors.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: notes,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'What happened? (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  context.read<HabitBloc>().add(
                        SetHabitDay(
                          habitId: habitId,
                          date: DateTime.now(),
                          status: HabitDayStatus.failed,
                          notes: notes.text.isEmpty ? null : notes.text,
                        ),
                      );
                  Navigator.pop(ctx);
                },
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFB45309),
                ),
                child: const Text('Log & Continue with Hope'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onDayTap(
    BuildContext context,
    DateTime date,
    HabitDayLog? existing,
  ) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _formatDate(date),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.check_circle, color: AppColors.emerald),
                title: const Text('Stayed strong this day'),
                onTap: () {
                  context.read<HabitBloc>().add(
                        SetHabitDay(
                          habitId: habitId,
                          date: date,
                          status: HabitDayStatus.clean,
                        ),
                      );
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                leading: const Icon(Icons.healing, color: Color(0xFFB45309)),
                title: const Text('Slipped this day'),
                onTap: () {
                  Navigator.pop(ctx);
                  _showSlipSheetForDate(context, date);
                },
              ),
              if (existing != null)
                ListTile(
                  leading: const Icon(Icons.clear, color: AppColors.textSecondary),
                  title: const Text('Clear this day'),
                  onTap: () async {
                    await sl<AppRepository>().clearHabitDay(habitId, date);
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (context.mounted) {
                      context.read<HabitBloc>().add(
                            LoadHabitDetail(
                              habitId: habitId,
                              month: context
                                  .read<HabitBloc>()
                                  .state
                                  .detail
                                  ?.visibleMonth,
                            ),
                          );
                    }
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSlipSheetForDate(BuildContext context, DateTime date) {
    final notes = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Log slip — ${_formatDate(date)}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: notes,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                context.read<HabitBloc>().add(
                      SetHabitDay(
                        habitId: habitId,
                        date: date,
                        status: HabitDayStatus.failed,
                        notes: notes.text.isEmpty ? null : notes.text,
                      ),
                    );
                Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showLegend(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Calendar Guide'),
        content: const Text(
          'Tap any day to log how you did.\n\n'
          '✅ Green = stayed strong\n'
          '❌ Red = slipped (seek tawbah)\n'
          'Empty = not logged yet\n\n'
          'Be honest — this journal is for your growth, not judgment.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  void _showSuccessPulse(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.emerald,
        content: const Row(
          children: [
            Icon(Icons.celebration, color: Colors.white),
            SizedBox(width: 8),
            Text('Another day won!'),
          ],
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String _monthName(DateTime d) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    return months[d.month - 1];
  }

  String _formatDate(DateTime d) => '${d.day}/${d.month}/${d.year}';
}

class _StreakHero extends StatelessWidget {
  const _StreakHero({
    required this.streak,
    required this.longest,
    required this.monthRate,
  });

  final int streak;
  final int longest;
  final double monthRate;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Row(
        children: [
          ProgressRing(
            progress: monthRate,
            size: 100,
            strokeWidth: 10,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$streak',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.emerald,
                  ),
                ),
                const Text('days', style: TextStyle(fontSize: 11)),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  HabitMotivation.streakMessage(streak),
                  style: const TextStyle(height: 1.4, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 8),
                Text(
                  'Best streak: $longest days',
                  style: TextStyle(
                    color: AppColors.goldMuted,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TodayButton extends StatelessWidget {
  const _TodayButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            children: [
              Icon(icon, color: color, size: 32)
                  .animate(onPlay: (c) => c.repeat(reverse: true))
                  .scale(
                    begin: const Offset(1, 1),
                    end: const Offset(1.08, 1.08),
                    duration: 1200.ms,
                  ),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: color,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonthStat extends StatelessWidget {
  const _MonthStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
      ],
    );
  }
}
