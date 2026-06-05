import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/hub_tile.dart';

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('More')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          HubTile(
            title: 'Achievements',
            subtitle: 'Consistency milestones',
            icon: Icons.emoji_events,
            onTap: () => context.push('/achievements'),
          ),
          HubTile(
            title: 'Settings',
            subtitle: 'Location, notifications, goals',
            icon: Icons.settings,
            onTap: () => context.push('/settings'),
          ),
        ],
      ),
    );
  }
}
