import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../injection.dart';
import '../../bloc/dhikr_bloc.dart';

class DhikrPage extends StatelessWidget {
  const DhikrPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<DhikrBloc>()..add(const LoadDhikr()),
      child: const _DhikrView(),
    );
  }
}

class _DhikrView extends StatelessWidget {
  const _DhikrView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dhikr')),
      body: BlocBuilder<DhikrBloc, DhikrState>(
        builder: (context, state) {
          final dhikr = state.dailyLog?.dhikr;
          if (dhikr == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              SwitchListTile(
                title: const Text('Morning Adhkar'),
                value: dhikr.morningAdhkar,
                activeThumbColor: AppColors.emerald,
                onChanged: (v) =>
                    context.read<DhikrBloc>().add(ToggleMorningAdhkar(v)),
              ),
              SwitchListTile(
                title: const Text('Evening Adhkar'),
                value: dhikr.eveningAdhkar,
                activeThumbColor: AppColors.emerald,
                onChanged: (v) =>
                    context.read<DhikrBloc>().add(ToggleEveningAdhkar(v)),
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Text(
                        '${dhikr.customCount}',
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.w800,
                          color: AppColors.emerald,
                        ),
                      ),
                      const Text('Custom Dhikr Count'),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () =>
                            context.read<DhikrBloc>().add(const IncrementDhikr()),
                        child: const Text('Tap to Count'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
