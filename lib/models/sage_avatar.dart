import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A selectable Sage character. The chosen avatar is shown on the Sage tab,
/// in the Sage chat sheet, and as the Sage button on the Battle Arena.
class SageAvatar {
  final String id;
  final String name;
  final String asset;
  final Color accent;
  final Color tint;
  final IconData? fallbackIcon;

  const SageAvatar({
    required this.id,
    required this.name,
    required this.asset,
    required this.accent,
    required this.tint,
    this.fallbackIcon,
  });
}

const List<SageAvatar> sageAvatars = [
  SageAvatar(
    id: 'owl',
    name: 'Tactical Owl',
    asset: 'assets/images/mascot_owl.png',
    accent: AppColors.lakeBlue,
    tint: AppColors.skyTint,
  ),
  SageAvatar(
    id: 'hourglass',
    name: 'Time Keeper',
    asset: 'assets/images/mascot_hourglass.png',
    accent: AppColors.periwinkle,
    tint: AppColors.primaryContainer,
  ),
  SageAvatar(
    id: 'flame',
    name: 'Ember Guide',
    asset: 'assets/images/mascot_flame.png',
    accent: AppColors.coralHeart,
    tint: AppColors.butterYellow,
  ),
  SageAvatar(
    id: 'orb',
    name: 'Mystic Orb',
    asset: 'assets/images/mascot_orb.png',
    accent: AppColors.mysticPurple,
    tint: Color(0xFFEDE4FF),
  ),
  SageAvatar(
    id: 'scroll',
    name: 'Lore Keeper',
    asset: 'assets/images/mascot_scroll.png',
    accent: AppColors.sageTeal,
    tint: AppColors.sageMint,
  ),
];

SageAvatar sageAvatarById(String? id) {
  return sageAvatars.firstWhere(
    (avatar) => avatar.id == id,
    orElse: () => sageAvatars.first,
  );
}
