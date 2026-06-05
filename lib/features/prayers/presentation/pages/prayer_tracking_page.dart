import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/period_banner.dart';
import '../../../../core/widgets/staggered_item.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/prayer_time_helper.dart';
import '../../../../core/widgets/prayer_heatmap.dart';
import '../../../../core/widgets/streak_chip.dart';
import '../../../../injection.dart';
import '../../../../data/models/enums.dart';
import '../../bloc/prayer_bloc.dart';

class PrayerTrackingPage extends StatelessWidget {
  const PrayerTrackingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PrayerBloc>()..add(const LoadPrayers()),
      child: const _PrayerView(),
    );
  }
}

class _PrayerView extends StatelessWidget {
  const _PrayerView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Prayer Tracking')),
      body: BlocBuilder<PrayerBloc, PrayerState>(
        builder: (context, state) {
          if (state.isLoading || state.dailyLog == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final onPeriod = state.isOnPeriod;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (onPeriod) PeriodBanner(day: state.periodStatus.currentDay),
              if (onPeriod) const SizedBox(height: 16),
              Row(
                children: [
                  StreakChip(label: 'Streak: ${state.streak} days'),
                  const Spacer(),
                  Text(
                    'Monthly: ${(state.monthlyRate * 100).round()}%',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ...state.dailyLog!.prayers.asMap().entries.map((entry) {
                final prayer = entry.value;
                return StaggeredItem(
                  index: entry.key,
                  child: Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              prayer.name.label,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Spacer(),
                            if (prayer.scheduledAt != null)
                              Text(
                                PrayerTimeHelper.formatTime(prayer.scheduledAt!),
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _ToggleRow(
                          label: 'Completed',
                          value: prayer.completed,
                          enabled: !onPeriod,
                          onChanged: (v) => context.read<PrayerBloc>().add(
                                TogglePrayerCompleted(prayer.name, v),
                              ),
                        ),
                        _ToggleRow(
                          label: 'On Time',
                          value: prayer.onTime,
                          enabled: !onPeriod,
                          onChanged: (v) => context.read<PrayerBloc>().add(
                                TogglePrayerOnTime(prayer.name, v),
                              ),
                        ),
                        _ToggleRow(
                          label: "Jama'ah",
                          value: prayer.inCongregation,
                          enabled: !onPeriod,
                          onChanged: (v) => context.read<PrayerBloc>().add(
                                TogglePrayerCongregation(prayer.name, v),
                              ),
                        ),
                      ],
                    ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 8),
              const Text(
                'Prayer Heatmap',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              PrayerHeatmap(logs: state.heatmap),
            ],
          );
        },
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.label,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        label,
        style: TextStyle(
          color: enabled ? null : AppColors.textSecondary,
        ),
      ),
      value: value,
      activeThumbColor: AppColors.emerald,
      onChanged: enabled ? onChanged : null,
    );
  }
}
