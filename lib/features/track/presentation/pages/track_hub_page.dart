import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/hub_tile.dart';

class TrackHubPage extends StatelessWidget {
  const TrackHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Track')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          HubTile(
            index: 0,
            title: 'Period Tracker',
            subtitle: 'Auto-pauses prayer & fasting during hayd',
            icon: Icons.spa_outlined,
            onTap: () => context.push('/period'),
          ),
          HubTile(
            index: 1,
            title: 'Break Free',
            subtitle: 'Calendar tracker — celebrate every clean day',
            icon: Icons.shield_moon,
            onTap: () => context.push('/habits'),
          ),
          HubTile(
            index: 2,
            title: 'Sadaqah',
            subtitle: 'Log your charity',
            icon: Icons.volunteer_activism,
            onTap: () => context.push('/sadaqah'),
          ),
          HubTile(
            index: 3,
            title: 'Night Reflection',
            subtitle: 'Journal before sleeping',
            icon: Icons.nightlight,
            onTap: () => context.push('/reflection'),
          ),
          HubTile(
            index: 4,
            title: 'Goals for Jannah',
            subtitle: 'Personal spiritual goals',
            icon: Icons.flag,
            onTap: () => context.push('/goals'),
          ),
        ],
      ),
    );
  }
}
