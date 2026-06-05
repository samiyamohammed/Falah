import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../injection.dart';
import '../../../theme/theme_cubit.dart';
import '../../bloc/settings_bloc.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SettingsBloc>()..add(LoadSettings()),
      child: const _SettingsView(),
    );
  }
}

class _SettingsView extends StatelessWidget {
  const _SettingsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          final settings = state.settings;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text('Location', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.location_on, color: AppColors.emerald),
                title: Text(settings.city ?? 'Not set'),
                subtitle: settings.latitude != null
                    ? Text(
                        '${settings.latitude!.toStringAsFixed(2)}, ${settings.longitude!.toStringAsFixed(2)}',
                      )
                    : const Text('Needed for prayer times'),
                trailing: state.isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : TextButton(
                        onPressed: () =>
                            context.read<SettingsBloc>().add(const UpdateLocation()),
                        child: const Text('Update'),
                      ),
              ),
              if (state.error != null)
                Text(state.error!, style: const TextStyle(color: AppColors.errorSoft)),
              const Divider(height: 32),
              const Text('Quran Daily Goal', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [1, 2, 5, 10].map((p) {
                  return ChoiceChip(
                    label: Text('$p pages'),
                    selected: settings.quranDailyGoalPages == p,
                    onSelected: (_) =>
                        context.read<SettingsBloc>().add(SetQuranGoal(p)),
                  );
                }).toList(),
              ),
              const Divider(height: 32),
              BlocBuilder<ThemeCubit, bool>(
                builder: (context, isDark) {
                  return SwitchListTile(
                    title: const Text('Dark Mode'),
                    value: isDark,
                    activeThumbColor: AppColors.emerald,
                    onChanged: (_) => context.read<ThemeCubit>().toggle(),
                  );
                },
              ),
              SwitchListTile(
                title: const Text('Notifications'),
                subtitle: const Text('Prayer, Quran, reflection reminders'),
                value: settings.notificationsEnabled,
                activeThumbColor: AppColors.emerald,
                onChanged: (v) =>
                    context.read<SettingsBloc>().add(ToggleNotifications(v)),
              ),
            ],
          );
        },
      ),
    );
  }
}
