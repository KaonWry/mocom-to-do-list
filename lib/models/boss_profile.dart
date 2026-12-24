import 'package:flutter/material.dart';

import 'quest.dart';

class BossProfile {
  final String name;
  final String stageName;
  final String asset;
  final QuestDifficulty weakness;
  final IconData icon;
  final Color color;

  const BossProfile({
    required this.name,
    required this.stageName,
    required this.asset,
    required this.weakness,
    required this.icon,
    required this.color,
  });
}

const List<BossProfile> defaultBossRoster = [
  BossProfile(
    name: 'Misty Slime',
    stageName: 'Misty Lake',
    asset: 'assets/images/boss_slime.jpg',
    weakness: QuestDifficulty.easy,
    icon: Icons.water_drop_rounded,
    color: Color(0xFF7BB3A3),
  ),
  BossProfile(
    name: 'Moss Golem',
    stageName: 'Amber Meadow',
    asset: 'assets/images/boss_golem.jpg',
    weakness: QuestDifficulty.medium,
    icon: Icons.landscape_rounded,
    color: Color(0xFFF2B84B),
  ),
  BossProfile(
    name: 'Hollow Knight',
    stageName: 'Lilac Keep',
    asset: 'assets/images/boss_knight.jpg',
    weakness: QuestDifficulty.hard,
    icon: Icons.shield_rounded,
    color: Color(0xFF7B88C9),
  ),
  BossProfile(
    name: 'Ember Dragon',
    stageName: 'Cinder Peak',
    asset: 'assets/images/boss_dragon.jpg',
    weakness: QuestDifficulty.hard,
    icon: Icons.whatshot_rounded,
    color: Color(0xFFF27979),
  ),
  BossProfile(
    name: 'Night Wisp',
    stageName: 'Void Gate',
    asset: 'assets/images/boss_wisp.jpg',
    weakness: QuestDifficulty.medium,
    icon: Icons.nights_stay_rounded,
    color: Color(0xFF9F85E8),
  ),
];
