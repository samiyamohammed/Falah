import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../injection.dart';
import '../../bloc/istighfar_bloc.dart';

class IstighfarPage extends StatefulWidget {
  const IstighfarPage({super.key});

  @override
  State<IstighfarPage> createState() => _IstighfarPageState();
}

class _IstighfarPageState extends State<IstighfarPage> {
  int _tapKey = 0;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<IstighfarBloc>()..add(LoadIstighfar()),
      child: Scaffold(
        appBar: AppBar(title: const Text('Istighfar')),
        body: BlocBuilder<IstighfarBloc, IstighfarState>(
          builder: (context, state) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'أَسْتَغْفِرُ اللَّه',
                      style: TextStyle(fontSize: 36, fontWeight: FontWeight.w600),
                    ).animate().fadeIn().slideY(begin: -0.2, end: 0),
                    const SizedBox(height: 8),
                    Text(
                      'Astaghfirullah',
                      style: TextStyle(color: AppColors.textSecondary),
                    ).animate().fadeIn(delay: 100.ms),
                    const SizedBox(height: 40),
                    GlassCard(
                      padding: const EdgeInsets.symmetric(
                        vertical: 32,
                        horizontal: 48,
                      ),
                      child: Text(
                        '${state.count}',
                        key: ValueKey(_tapKey),
                        style: const TextStyle(
                          fontSize: 72,
                          fontWeight: FontWeight.w800,
                          color: AppColors.emerald,
                        ),
                      )
                          .animate()
                          .scale(
                            begin: const Offset(1.2, 1.2),
                            end: const Offset(1, 1),
                            duration: 300.ms,
                            curve: Curves.easeOutBack,
                          )
                          .fadeIn(duration: 200.ms),
                    ),
                    const SizedBox(height: 40),
                    Material(
                      color: AppColors.emerald,
                      borderRadius: BorderRadius.circular(20),
                      elevation: 4,
                      shadowColor: AppColors.emerald.withValues(alpha: 0.4),
                      child: InkWell(
                        onTap: () {
                          setState(() => _tapKey++);
                          context.read<IstighfarBloc>().add(IncrementIstighfar());
                        },
                        borderRadius: BorderRadius.circular(20),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 40,
                            vertical: 20,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.touch_app, color: Colors.white),
                              SizedBox(width: 10),
                              Text(
                                'Tap to Count',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                        .animate(onPlay: (c) => c.repeat(reverse: true))
                        .scale(
                          begin: const Offset(1, 1),
                          end: const Offset(1.03, 1.03),
                          duration: 1200.ms,
                        ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
