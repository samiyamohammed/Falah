import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/streak_chip.dart';
import '../../../../injection.dart';
import '../../bloc/quran_bloc.dart';

class QuranTrackingPage extends StatelessWidget {
  const QuranTrackingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<QuranBloc>()..add(const LoadQuran()),
      child: const _QuranView(),
    );
  }
}

class _QuranView extends StatelessWidget {
  const _QuranView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quran Tracking')),
      body: BlocBuilder<QuranBloc, QuranState>(
        builder: (context, state) {
          if (state.isLoading || state.dailyLog == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final quran = state.dailyLog!.quran;
          final progress = quran.goalPages == 0
              ? 0.0
              : (quran.pagesRead / quran.goalPages).clamp(0, 1);

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              StreakChip(
                label: '${state.streak} day streak',
                icon: Icons.menu_book,
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        '${quran.pagesRead} / ${quran.goalPages} pages',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: progress.toDouble(),
                          minHeight: 12,
                          color: AppColors.emerald,
                          backgroundColor: AppColors.emerald.withValues(alpha: 0.15),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text('Daily Goal', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [1, 2, 5].map((p) {
                  return ChoiceChip(
                    label: Text('$p pages'),
                    selected: quran.goalPages == p,
                    onSelected: (_) {
                      context.read<QuranBloc>().add(SetQuranGoal(p));
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () =>
                          context.read<QuranBloc>().add(const AddQuranPages(1)),
                      icon: const Icon(Icons.add),
                      label: const Text('+1 Page'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          context.read<QuranBloc>().add(const AddQuranPages(2)),
                      icon: const Icon(Icons.add),
                      label: const Text('+2 Pages'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text('Surahs Completed', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              if (quran.surahsCompleted.isEmpty)
                const Text('No surahs logged yet')
              else
                Wrap(
                  spacing: 8,
                  children: quran.surahsCompleted
                      .map((s) => Chip(label: Text(s)))
                      .toList(),
                ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => _showSurahDialog(context),
                child: const Text('Add Surah'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showSurahDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Surah'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'e.g. Al-Mulk'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                context.read<QuranBloc>().add(AddSurah(controller.text));
              }
              Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
