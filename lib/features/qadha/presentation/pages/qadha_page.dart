import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../data/models/enums.dart';
import '../../../../injection.dart';
import '../../bloc/qadha_bloc.dart';

class QadhaPage extends StatelessWidget {
  const QadhaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<QadhaBloc>()..add(const LoadQadha()),
      child: const _QadhaView(),
    );
  }
}

class _QadhaView extends StatelessWidget {
  const _QadhaView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Missed Prayer Qadha')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        child: const Icon(Icons.add),
      ),
      body: BlocBuilder<QadhaBloc, QadhaState>(
        builder: (context, state) {
          if (state.debts.isEmpty) {
            return const Center(
              child: Text('No qadha debts recorded. Alhamdulillah!'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: state.debts.length,
            itemBuilder: (context, index) {
              final debt = state.debts[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text('${debt.prayer.label} — ${debt.owedCount} owed'),
                  subtitle: debt.reason != null ? Text(debt.reason!) : null,
                  trailing: FilledButton(
                    onPressed: () =>
                        context.read<QadhaBloc>().add(RepayQadha(debt.id)),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.emerald,
                    ),
                    child: const Text('Repay 1'),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    var prayer = PrayerName.fajr;
    final count = TextEditingController(text: '1');
    final reason = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Add Qadha Debt'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButton<PrayerName>(
                value: prayer,
                isExpanded: true,
                items: PrayerName.values
                    .map((p) => DropdownMenuItem(value: p, child: Text(p.label)))
                    .toList(),
                onChanged: (v) => setState(() => prayer = v!),
              ),
              TextField(
                controller: count,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Count owed'),
              ),
              TextField(
                controller: reason,
                decoration: const InputDecoration(labelText: 'Reason (optional)'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                context.read<QadhaBloc>().add(
                      AddQadhaDebt(
                        prayer: prayer,
                        count: int.tryParse(count.text) ?? 1,
                        reason: reason.text.isEmpty ? null : reason.text,
                      ),
                    );
                Navigator.pop(ctx);
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }
}
