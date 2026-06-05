import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/falah_background.dart';
import '../../../../core/widgets/period_banner.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/progress_ring.dart';
import '../../../../core/widgets/staggered_item.dart';
import '../../../../data/models/enums.dart';
import '../../../../injection.dart';
import '../../bloc/fasting_bloc.dart';

class FastingPage extends StatelessWidget {
  const FastingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<FastingBloc>()..add(LoadFasting()),
      child: const _FastingView(),
    );
  }
}

class _FastingView extends StatelessWidget {
  const _FastingView();

  @override
  Widget build(BuildContext context) {
    return FalahBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Fasting')),
        body: BlocBuilder<FastingBloc, FastingState>(
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            final log = state.log;

            final onPeriod = state.isOnPeriod;

            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (onPeriod) ...[
                  PeriodBanner(
                    day: state.periodStatus.currentDay,
                    compact: true,
                  ),
                  const SizedBox(height: 12),
                ],
                StaggeredItem(
                  index: 0,
                  child: GlassCard(
                    goldBorder: true,
                    child: SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Fasted Today?',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        onPeriod
                            ? 'Fasting is exempt during hayd'
                            : 'Mondays, Thursdays, Ramadan & voluntary',
                      ),
                      value: onPeriod ? false : (log?.fasted ?? false),
                      activeThumbColor: AppColors.gold,
                      activeTrackColor: AppColors.gold.withValues(alpha: 0.35),
                      onChanged: onPeriod
                          ? null
                          : (v) {
                              context.read<FastingBloc>().add(
                                    UpdateFasting(
                                      fasted: v,
                                      type: log?.type ?? FastingType.voluntary,
                                    ),
                                  );
                            },
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                StaggeredItem(
                  index: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Fasting Type',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: FastingType.values
                            .where((t) => t != FastingType.none)
                            .map(
                              (type) => ChoiceChip(
                                label: Text(type.label),
                                selected: log?.type == type,
                                onSelected: (_) {
                                  context.read<FastingBloc>().add(
                                        UpdateFasting(fasted: true, type: type),
                                      );
                                },
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                StaggeredItem(
                  index: 2,
                  child: _QadhaSection(state: state),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _QadhaSection extends StatelessWidget {
  const _QadhaSection({required this.state});

  final FastingState state;

  @override
  Widget build(BuildContext context) {
    final profile = state.qadhaProfile;
    final hasDebt = profile.daysOwed > 0;

    return GlassCard(
      goldBorder: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.wb_twilight, color: AppColors.gold, size: 28),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Ramadan Qadha',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
              ),
              IconButton(
                onPressed: () => _showSetDaysDialog(context),
                icon: Icon(Icons.edit_outlined, color: AppColors.gold),
                tooltip: 'Set days owed',
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            hasDebt
                ? 'Missed fasts from Ramadan ${profile.ramadanYear ?? ''} — make them up when you can.'
                : 'Set how many Ramadan fasts you still need to make up.',
            style: TextStyle(
              color: AppColors.textSecondary,
              height: 1.4,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 20),
          if (!hasDebt)
            FilledButton.icon(
              onPressed: () => _showSetDaysDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Add Qadha Days Owed'),
            )
          else ...[
            Center(
              child: ProgressRing(
                progress: state.qadhaProgress,
                size: 120,
                strokeWidth: 10,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${state.qadhaCompleted}',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: AppColors.gold,
                      ),
                    ),
                    Text(
                      'of ${profile.daysOwed}',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ).animate().fadeIn().scale(curve: Curves.easeOutBack),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _QadhaStat(
                  label: 'Completed',
                  value: '${state.qadhaCompleted}',
                  color: AppColors.gold,
                ),
                _QadhaStat(
                  label: 'Remaining',
                  value: '${state.qadhaRemaining}',
                  color: AppColors.emeraldLight,
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (state.qadhaRemaining > 0)
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    context.read<FastingBloc>().add(
                          const MarkFastingQadhaComplete(),
                        );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Qadha fast marked complete. ${state.qadhaRemaining - 1} remaining.',
                        ),
                        backgroundColor: AppColors.forestLight,
                      ),
                    );
                  },
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Mark Qadha Fast Complete Today'),
                ),
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.gold.withValues(alpha: 0.35),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.celebration, color: AppColors.gold),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Alhamdulillah — all Ramadan qadha fasts completed!',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn().shimmer(
                    duration: 2000.ms,
                    color: AppColors.gold.withValues(alpha: 0.2),
                  ),
            if (state.qadhaCompletions.isNotEmpty) ...[
              const SizedBox(height: 24),
              const Text(
                'Recent Qadha Fasts',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              ...state.qadhaCompletions.take(5).map(
                    (c) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.check_circle,
                        color: AppColors.gold.withValues(alpha: 0.8),
                      ),
                      title: Text(DateFormat.yMMMd().format(c.date)),
                      subtitle: c.notes != null ? Text(c.notes!) : null,
                    ),
                  ),
            ],
          ],
        ],
      ),
    );
  }

  void _showSetDaysDialog(BuildContext context) {
    final days = TextEditingController(
      text: state.qadhaProfile.daysOwed > 0
          ? '${state.qadhaProfile.daysOwed}'
          : '',
    );
    final year = TextEditingController(
      text: '${state.qadhaProfile.ramadanYear ?? DateTime.now().year - 1}',
    );
    final notes = TextEditingController(text: state.qadhaProfile.notes);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ramadan Qadha Debt'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: days,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Days to make up',
                hintText: 'e.g. 7',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: year,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Ramadan year',
                hintText: 'e.g. 2025',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: notes,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final count = int.tryParse(days.text) ?? 0;
              if (count > 0) {
                context.read<FastingBloc>().add(
                      SetFastingQadhaOwed(
                        days: count,
                        ramadanYear: int.tryParse(year.text),
                        notes: notes.text.isEmpty ? null : notes.text,
                      ),
                    );
              }
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class _QadhaStat extends StatelessWidget {
  const _QadhaStat({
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
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        Text(label, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
      ],
    );
  }
}
