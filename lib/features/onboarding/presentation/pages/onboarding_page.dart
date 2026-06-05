import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../../core/widgets/falah_background.dart';
import '../../../../injection.dart';
import '../../../settings/bloc/settings_bloc.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SettingsBloc>()..add(LoadSettings()),
      child: const _OnboardingView(),
    );
  }
}

class _OnboardingView extends StatelessWidget {
  const _OnboardingView();

  @override
  Widget build(BuildContext context) {
    return FalahBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              const AppLogo(size: 96, borderRadius: 22)
                  .animate()
                  .fadeIn(duration: 600.ms)
                  .scale(
                    begin: const Offset(0.85, 0.85),
                    end: const Offset(1, 1),
                    curve: Curves.easeOutBack,
                  ),
              const SizedBox(height: 24),
              Text(
                'Falah',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Your personal Islamic companion for worship, reflection, and consistent self-improvement.',
                style: TextStyle(fontSize: 16, height: 1.5, color: AppColors.textSecondary),
              ),
              const Spacer(),
              BlocConsumer<SettingsBloc, SettingsState>(
                listener: (context, state) async {
                  if (state.settings.latitude != null && !state.settings.onboardingComplete) {
                    context.read<SettingsBloc>().add(CompleteOnboarding());
                  }
                  if (state.settings.onboardingComplete) {
                    context.go('/');
                  }
                },
                builder: (context, state) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FilledButton.icon(
                        onPressed: state.isLoading
                            ? null
                            : () => context
                                .read<SettingsBloc>()
                                .add(const UpdateLocation()),
                        icon: const Icon(Icons.location_on),
                        label: const Text('Enable Location for Prayer Times'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: () {
                          context.read<SettingsBloc>().add(CompleteOnboarding());
                        },
                        child: const Text('Continue without location'),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
