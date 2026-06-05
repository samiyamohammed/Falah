import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/hub_tile.dart';

class WorshipHubPage extends StatelessWidget {
  const WorshipHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Worship')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          HubTile(
            index: 0,
            title: 'Prayer Tracking',
            subtitle: 'Track 5 daily prayers with times',
            icon: Icons.mosque,
            onTap: () => context.push('/prayers'),
          ),
          HubTile(
            index: 1,
            title: 'Quran',
            subtitle: 'Pages, surahs, and streaks',
            icon: Icons.menu_book,
            onTap: () => context.push('/quran'),
          ),
          HubTile(
            index: 2,
            title: 'Dhikr',
            subtitle: 'Morning & evening adhkar',
            icon: Icons.favorite,
            onTap: () => context.push('/dhikr'),
          ),
          HubTile(
            index: 3,
            title: 'Istighfar Counter',
            subtitle: 'Tap to count istighfar',
            icon: Icons.touch_app,
            onTap: () => context.push('/istighfar'),
          ),
          HubTile(
            index: 4,
            title: 'Missed Prayer Qadha',
            subtitle: 'Track and repay missed prayers',
            icon: Icons.history,
            onTap: () => context.push('/qadha'),
          ),
          HubTile(
            index: 5,
            title: 'Fasting',
            subtitle: 'Mondays, Thursdays & Ramadan',
            icon: Icons.wb_sunny_outlined,
            onTap: () => context.push('/fasting'),
          ),
        ],
      ),
    );
  }
}
