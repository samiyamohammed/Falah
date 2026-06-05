import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../injection.dart';
import '../../bloc/reflection_bloc.dart';

class ReflectionPage extends StatefulWidget {
  const ReflectionPage({super.key});

  @override
  State<ReflectionPage> createState() => _ReflectionPageState();
}

class _ReflectionPageState extends State<ReflectionPage> {
  bool _allPrayers = false;
  bool _quranRead = false;
  final _bestDeed = TextEditingController();
  final _improve = TextEditingController();

  @override
  void dispose() {
    _bestDeed.dispose();
    _improve.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ReflectionBloc>()
        ..add(LoadReflection())
        ..add(LoadJournal()),
      child: Scaffold(
        appBar: AppBar(title: const Text('Night Reflection')),
        body: BlocConsumer<ReflectionBloc, ReflectionState>(
          listener: (context, state) {
            if (state.saved) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Reflection saved')),
              );
            }
          },
          builder: (context, state) {
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Icon(Icons.nightlight_round, size: 48, color: AppColors.gold),
                const SizedBox(height: 8),
                const Text(
                  'Reflect on your day with sincerity',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 24),
                _BoolQuestion(
                  question: 'Did you pray all 5 prayers?',
                  value: _allPrayers,
                  onChanged: (v) => setState(() => _allPrayers = v),
                ),
                _BoolQuestion(
                  question: 'Did you read Quran?',
                  value: _quranRead,
                  onChanged: (v) => setState(() => _quranRead = v),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _bestDeed,
                  decoration: const InputDecoration(
                    labelText: 'Best deed today?',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _improve,
                  decoration: const InputDecoration(
                    labelText: 'What to improve tomorrow?',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () {
                    context.read<ReflectionBloc>().add(
                          SaveReflection(
                            allPrayersDone: _allPrayers,
                            quranRead: _quranRead,
                            bestDeed: _bestDeed.text,
                            improveTomorrow: _improve.text,
                          ),
                        );
                  },
                  child: const Text('Save Reflection'),
                ),
                const SizedBox(height: 32),
                const Text(
                  'Journal',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
                ),
                const SizedBox(height: 12),
                ...state.journal.take(10).map(
                      (e) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(e.dateKey),
                          subtitle: Text(
                            e.bestDeed ?? 'No notes',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BoolQuestion extends StatelessWidget {
  const _BoolQuestion({
    required this.question,
    required this.value,
    required this.onChanged,
  });

  final String question;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(child: Text(question)),
          ChoiceChip(
            label: const Text('Yes'),
            selected: value,
            onSelected: (_) => onChanged(true),
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text('No'),
            selected: !value,
            onSelected: (_) => onChanged(false),
          ),
        ],
      ),
    );
  }
}
