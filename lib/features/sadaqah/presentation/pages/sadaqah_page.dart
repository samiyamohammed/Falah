import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../injection.dart';
import '../../bloc/sadaqah_bloc.dart';

class SadaqahPage extends StatelessWidget {
  const SadaqahPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SadaqahBloc>()..add(const LoadSadaqah()),
      child: const _SadaqahView(),
    );
  }
}

class _SadaqahView extends StatelessWidget {
  const _SadaqahView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sadaqah Tracker')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        child: const Icon(Icons.add),
      ),
      body: BlocBuilder<SadaqahBloc, SadaqahState>(
        builder: (context, state) {
          if (state.logs.isEmpty) {
            return const Center(
              child: Text('No sadaqah logged yet. Give for the sake of Allah.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: state.logs.length,
            itemBuilder: (context, index) {
              final log = state.logs[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const Icon(Icons.volunteer_activism, color: AppColors.gold),
                  title: Text(log.description ?? 'Sadaqah'),
                  subtitle: Text(DateFormat.yMMMd().format(log.date)),
                  trailing: log.amount > 0 ? Text('\$${log.amount.toStringAsFixed(0)}') : null,
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    final desc = TextEditingController();
    final amount = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log Sadaqah'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: desc,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            TextField(
              controller: amount,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Amount (optional)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              context.read<SadaqahBloc>().add(
                    AddSadaqahEntry(
                      description: desc.text,
                      amount: double.tryParse(amount.text) ?? 0,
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
