import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../data/models/enums.dart';
import '../../../../injection.dart';
import '../../bloc/jannah_goals_bloc.dart';

class JannahGoalsPage extends StatelessWidget {
  const JannahGoalsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<JannahGoalsBloc>()..add(const LoadJannahGoals()),
      child: const _GoalsView(),
    );
  }
}

class _GoalsView extends StatelessWidget {
  const _GoalsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Goals for Jannah')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateDialog(context),
        child: const Icon(Icons.add),
      ),
      body: BlocBuilder<JannahGoalsBloc, JannahGoalsState>(
        builder: (context, state) {
          if (state.goals.isEmpty) {
            return const Center(
              child: Text('Set a spiritual goal and work toward Jannah.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: state.goals.length,
            itemBuilder: (context, index) {
              final goal = state.goals[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        goal.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (goal.description != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          goal.description!,
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ],
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: goal.progress,
                          minHeight: 10,
                          color: AppColors.gold,
                          backgroundColor: AppColors.gold.withValues(alpha: 0.15),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${goal.currentValue} / ${goal.targetValue}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton(
                        onPressed: () => context.read<JannahGoalsBloc>().add(
                              UpdateGoalProgress(goalId: goal.id, increment: 1),
                            ),
                        child: const Text('+ Log Progress'),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showCreateDialog(BuildContext context) {
    final title = TextEditingController();
    final desc = TextEditingController();
    final target = TextEditingController(text: '100');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New Spiritual Goal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: title,
              decoration: const InputDecoration(labelText: 'Goal title'),
            ),
            TextField(
              controller: desc,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            TextField(
              controller: target,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Target value'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (title.text.isNotEmpty) {
                context.read<JannahGoalsBloc>().add(
                      CreateJannahGoal(
                        title: title.text,
                        description: desc.text.isEmpty ? null : desc.text,
                        targetValue: int.tryParse(target.text) ?? 100,
                        category: GoalCategory.worship,
                      ),
                    );
              }
              Navigator.pop(ctx);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}
