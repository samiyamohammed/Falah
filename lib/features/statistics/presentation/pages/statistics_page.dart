import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/prayer_heatmap.dart';
import '../../../../core/widgets/trend_chart.dart';
import '../../../../data/models/daily_log.dart';
import '../../../../injection.dart';
import '../../bloc/statistics_bloc.dart';

class StatisticsPage extends StatelessWidget {
  const StatisticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<StatisticsBloc>()..add(LoadStatistics()),
      child: const _StatsView(),
    );
  }
}

class _StatsView extends StatelessWidget {
  const _StatsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: BlocBuilder<StatisticsBloc, StatisticsState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _StatCard(
                title: 'Prayer Completion',
                value: '${(state.prayerCompletionRate * 100).round()}%',
                color: AppColors.emerald,
              ),
              const SizedBox(height: 12),
              _StatCard(
                title: 'Quran Consistency',
                value: '${(state.quranConsistency * 100).round()}%',
                color: AppColors.gold,
              ),
              const SizedBox(height: 24),
              const Text('Accountability Scores', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              Row(
                children: [
                  _MiniScore('Today', state.todayScore),
                  _MiniScore('Week', state.weeklyScore),
                  _MiniScore('Month', state.monthlyScore),
                ],
              ),
              const SizedBox(height: 24),
              const Text('Weekly Trend', style: TextStyle(fontWeight: FontWeight.w700)),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: TrendChart(data: state.weeklyTrend, height: 160),
                ),
              ),
              const SizedBox(height: 24),
              const Text('Monthly Prayer Heatmap', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              PrayerHeatmap(logs: state.monthLogs),
              const SizedBox(height: 24),
              const Text('Habit-Free Streaks', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              ...state.habitStreaks.entries.map(
                (e) => ListTile(
                  title: Text(e.key),
                  trailing: Text('${e.value} days'),
                ),
              ),
              const SizedBox(height: 24),
              const Text('Yearly Overview', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              SizedBox(
                height: 200,
                child: BarChart(
                  BarChartData(
                    gridData: const FlGridData(show: false),
                    titlesData: const FlTitlesData(show: false),
                    borderData: FlBorderData(show: false),
                    barGroups: _yearlyBars(state.yearLogs),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<BarChartGroupData> _yearlyBars(List<DailyLog> logs) {
    final monthly = List.filled(12, 0.0);
    for (final log in logs) {
      final month = log.date.month - 1;
      monthly[month] += log.prayersCompleted / 5;
    }
    return monthly.asMap().entries.map((e) {
      return BarChartGroupData(
        x: e.key,
        barRods: [
          BarChartRodData(
            toY: e.value,
            color: AppColors.emerald,
            width: 12,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
        ],
      );
    }).toList();
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.color,
  });

  final String title;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 48,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: AppColors.textSecondary)),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniScore extends StatelessWidget {
  const _MiniScore(this.label, this.score);

  final String label;
  final int score;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Text(label, style: const TextStyle(fontSize: 12)),
              Text(
                '$score',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
