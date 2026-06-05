import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/period_messages.dart';
import '../../../../core/widgets/falah_background.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/period_banner.dart';
import '../../../../core/widgets/period_calendar.dart';
import '../../../../core/widgets/staggered_item.dart';
import '../../../../data/models/period_models.dart';
import '../../../../injection.dart';
import '../../bloc/period_bloc.dart';

class PeriodTrackerPage extends StatelessWidget {
  const PeriodTrackerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PeriodBloc>()..add(const LoadPeriod()),
      child: const _PeriodView(),
    );
  }
}

class _PeriodView extends StatefulWidget {
  const _PeriodView();

  @override
  State<_PeriodView> createState() => _PeriodViewState();
}

class _PeriodViewState extends State<_PeriodView> {
  late DateTime _visibleMonth = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return FalahBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Cycle Tracker')),
        body: BlocBuilder<PeriodBloc, PeriodState>(
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            final status = state.status;
            final hasActive =
                state.cycles.any((c) => c.endDate == null);

            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (status.isOnPeriod)
                  PeriodBanner(day: status.currentDay),
                StaggeredItem(
                  index: 0,
                  child: GlassCard(
                    goldBorder: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          status.isOnPeriod
                              ? PeriodMessages.dayMessage(
                                  status.currentDay ?? 1,
                                )
                              : 'You are not on your period',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (!status.isOnPeriod &&
                            status.daysUntilNext != null)
                          Text(
                            PeriodMessages.daysUntilNext(
                              status.daysUntilNext!,
                            ),
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        if (status.predictedNextStart != null &&
                            !status.isOnPeriod)
                          Text(
                            'Around ${DateFormat.yMMMd().format(status.predictedNextStart!)}',
                            style: TextStyle(
                              color: AppColors.gold,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: hasActive
                                    ? null
                                    : () => _confirmStart(context),
                                icon: const Icon(Icons.play_circle_outline),
                                label: const Text('Start Period'),
                                style: FilledButton.styleFrom(
                                  backgroundColor: PeriodBanner.periodColor,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: hasActive
                                    ? () => _confirmEnd(context)
                                    : null,
                                icon: const Icon(Icons.stop_circle_outlined),
                                label: const Text('End Period'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                StaggeredItem(
                  index: 1,
                  child: GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Worship during Hayd',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        _ExemptRow(
                          icon: Icons.mosque_outlined,
                          label: 'Salah',
                          exempt: true,
                        ),
                        _ExemptRow(
                          icon: Icons.wb_sunny_outlined,
                          label: 'Fasting',
                          exempt: true,
                        ),
                        _ExemptRow(
                          icon: Icons.menu_book_outlined,
                          label: 'Quran',
                          exempt: false,
                        ),
                        _ExemptRow(
                          icon: Icons.favorite_outline,
                          label: 'Dhikr',
                          exempt: false,
                        ),
                        _ExemptRow(
                          icon: Icons.shield_moon_outlined,
                          label: 'Habit tracking',
                          exempt: false,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    IconButton(
                      onPressed: () => setState(() {
                        _visibleMonth = DateTime(
                          _visibleMonth.year,
                          _visibleMonth.month - 1,
                          1,
                        );
                      }),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: Text(
                        DateFormat.yMMMM().format(_visibleMonth),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(() {
                        _visibleMonth = DateTime(
                          _visibleMonth.year,
                          _visibleMonth.month + 1,
                          1,
                        );
                      }),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                StaggeredItem(
                  index: 2,
                  child: GlassCard(
                    child: PeriodCalendar(
                      month: _visibleMonth,
                      cycles: state.cycles,
                      settings: status.settings,
                      predictedNext: status.predictedNextStart,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                StaggeredItem(
                  index: 3,
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Cycle settings'),
                    subtitle: Text(
                      'Avg cycle: ${status.settings.averageCycleLength} days · '
                      'Avg period: ${status.settings.averagePeriodLength} days',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showSettings(context, status.settings),
                  ),
                ),
                if (state.cycles.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'History',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  ...state.cycles.take(6).map(
                        (c) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            Icons.water_drop_outlined,
                            color: PeriodBanner.periodColor,
                          ),
                          title: Text(
                            DateFormat.yMMMd().format(c.startDate),
                          ),
                          subtitle: Text(
                            c.endDate != null
                                ? '${c.lengthInDays} days'
                                : 'Ongoing',
                          ),
                        ),
                      ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  void _confirmStart(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Start period?'),
        content: const Text(PeriodMessages.startConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              context.read<PeriodBloc>().add(const StartPeriod());
              Navigator.pop(ctx);
            },
            child: const Text('Start'),
          ),
        ],
      ),
    );
  }

  void _confirmEnd(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('End period?'),
        content: const Text(PeriodMessages.endConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              context.read<PeriodBloc>().add(const EndPeriod());
              Navigator.pop(ctx);
            },
            child: const Text('End'),
          ),
        ],
      ),
    );
  }

  void _showSettings(BuildContext context, PeriodSettings settings) {
    final cycleLen = TextEditingController(
      text: '${settings.averageCycleLength}',
    );
    final periodLen = TextEditingController(
      text: '${settings.averagePeriodLength}',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cycle Settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: cycleLen,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Average cycle length (days)',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: periodLen,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Average period length (days)',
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
              context.read<PeriodBloc>().add(
                    UpdatePeriodSettings(
                      settings.copyWith(
                        averageCycleLength:
                            int.tryParse(cycleLen.text) ?? 28,
                        averagePeriodLength:
                            int.tryParse(periodLen.text) ?? 5,
                      ),
                    ),
                  );
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class _ExemptRow extends StatelessWidget {
  const _ExemptRow({
    required this.icon,
    required this.label,
    required this.exempt,
  });

  final IconData icon;
  final String label;
  final bool exempt;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Expanded(child: Text(label)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: exempt
                  ? PeriodBanner.periodColor.withValues(alpha: 0.15)
                  : AppColors.emeraldLight.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              exempt ? 'Paused' : 'Continue',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: exempt ? PeriodBanner.periodColor : AppColors.emeraldLight,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
