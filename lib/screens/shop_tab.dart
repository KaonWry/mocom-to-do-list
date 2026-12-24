import 'package:flutter/material.dart';

import '../models/boss_profile.dart';
import '../theme/animations.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// ChronoQuest — Hero Upgrade & Level Up Hub.
/// 1:1 recreation of the "hero_upgrade_level_up_hub" reference screen.
class HeroHubTab extends StatefulWidget {
  final int gold;
  final int gems;
  final int playerLevel;
  final int weaponLevel;
  final int bonusWeaponDamage;
  final int weaponUpgradeCost;
  final int activeQuestCount;
  final bool isRageActive;
  final bool isWisdomActive;
  final int inventoryCount;
  final VoidCallback onLevelUpWeapon;
  final VoidCallback onOpenBattle;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenHistory;
  final VoidCallback onOpenInventory;
  final VoidCallback onOpenShop;
  final VoidCallback onOpenDex;

  const HeroHubTab({
    super.key,
    required this.gold,
    required this.gems,
    required this.playerLevel,
    required this.weaponLevel,
    required this.bonusWeaponDamage,
    required this.weaponUpgradeCost,
    required this.activeQuestCount,
    required this.isRageActive,
    required this.isWisdomActive,
    required this.inventoryCount,
    required this.onLevelUpWeapon,
    required this.onOpenBattle,
    required this.onOpenSettings,
    required this.onOpenHistory,
    required this.onOpenInventory,
    required this.onOpenShop,
    required this.onOpenDex,
  });

  @override
  State<HeroHubTab> createState() => _HeroHubTabState();
}

class _HeroHubTabState extends State<HeroHubTab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambient;

  @override
  void initState() {
    super.initState();
    _ambient = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    );
    if (!kTestEnvironment) _ambient.repeat(reverse: true);
  }

  @override
  void dispose() {
    _ambient.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final topInset = media.padding.top;
    final bottomInset = media.padding.bottom;
    final noMotion = !motionEnabled(context);

    final itemLevel = widget.weaponLevel + 1;
    final cost = widget.weaponUpgradeCost;
    final canAfford = widget.gold >= cost;

    return ColoredBox(
      color: AppColors.warmCream,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRect(
            child: AnimatedBuilder(
              animation: _ambient,
              builder: (context, child) {
                final t = noMotion ? 0.5 : _ambient.value;
                return Transform.scale(
                  scale: 1.02 + 0.015 * t,
                  alignment: const Alignment(0, -0.1),
                  child: Transform.translate(
                    offset: Offset((t - 0.5) * 8, (t - 0.5) * -4),
                    child: child,
                  ),
                );
              },
              child: Image.asset(
                'assets/images/hub_bg.jpg',
                fit: BoxFit.cover,
                alignment: Alignment.center,
                gaplessPlayback: true,
              ),
            ),
          ),
          // Top resource pill
          Positioned(
            top: topInset + 16,
            left: 0,
            right: 0,
            child: Center(child: _buildResourceBar()),
          ),
          // Right utility rail
          Positioned(
            right: 12,
            top: topInset + 82,
            child: _buildUtilityRail(),
          ),
          // Bottom upgrade controls
          Positioned(
            left: 0,
            right: 0,
            bottom: bottomInset + 24,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildCategoryButton(
                        icon: AppIcons.swords,
                        selected: true,
                        label: 'Weapon Upgrades',
                        onTap: () {},
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.bottomCenter,
                    children: [
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(AppRadius.xl),
                            bottom: Radius.circular(AppRadius.lg),
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x1F4A5568),
                              blurRadius: 32,
                              offset: Offset(0, 12),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconPop(
                                  trigger: widget.weaponLevel,
                                  enabled: motionEnabled(context),
                                  child: Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryContainer,
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.md,
                                      ),
                                      boxShadow: AppColors.cardShadow,
                                    ),
                                    child: const Icon(
                                      AppIcons.swords,
                                      color: AppColors.onPrimaryContainer,
                                      size: 24,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Lv. $itemLevel',
                                  style: AppTextStyles.labelSm.copyWith(
                                    fontFeatures: kTabularFigures,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Oakwood Blade',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.titleMd,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '▲ +5 DMG',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.labelSm.copyWith(
                                      color: AppColors.onSurfaceVariant,
                                      fontFeatures: kTabularFigures,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Pressable(
                              onTap: canAfford ? widget.onLevelUpWeapon : null,
                              child: Opacity(
                                opacity: canAfford ? 1 : 0.55,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.lg,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.primary.withValues(
                                          alpha: 0.25,
                                        ),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            AppIcons.monetizationOn,
                                            size: 13,
                                            color: AppColors.coinGold,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            formatNumber(cost),
                                            style: AppTextStyles.labelSm
                                                .copyWith(
                                                  color: AppColors.onPrimary,
                                                  fontFeatures:
                                                      kTabularFigures,
                                                ),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        'Level Up',
                                        style: AppTextStyles.labelLg.copyWith(
                                          color: AppColors.onPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Notched center circular button -> Battle
                      Positioned(
                        bottom: 2,
                        child: Tooltip(
                          message: 'Active Quests & Battle',
                          child: Pressable(
                            onTap: widget.onOpenBattle,
                            pressedScale: 0.9,
                            child: Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.questBoard,
                                  width: 4,
                                ),
                                boxShadow: AppColors.elevatedShadow,
                              ),
                              child: const Icon(
                                AppIcons.swords,
                                color: AppColors.primary,
                                size: 23,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (widget.activeQuestCount > 0)
                        Positioned(
                          bottom: 30,
                          child: Transform.translate(
                            offset: const Offset(18, 0),
                            child: Container(
                              constraints: const BoxConstraints(minWidth: 20),
                              height: 20,
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: AppColors.butterYellow,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.pill,
                                ),
                                border: Border.all(
                                  color: AppColors.surface,
                                  width: 2,
                                ),
                              ),
                              child: Text(
                                '${widget.activeQuestCount}',
                                style: AppTextStyles.labelXs.copyWith(
                                  fontFeatures: kTabularFigures,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResourceBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppColors.elevatedShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconPop(
                trigger: widget.gold,
                enabled: motionEnabled(context),
                child: const Icon(
                  AppIcons.monetizationOn,
                  size: 20,
                  color: AppColors.coinGold,
                ),
              ),
              const SizedBox(width: 4),
              CountTicker(
                value: widget.gold,
                formatter: formatNumber,
                style: AppTextStyles.headlineMd,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _resourceItem(
                AppIcons.diamond,
                AppColors.mysticPurple,
                '${widget.gems}',
              ),
              const SizedBox(width: 12),
              _resourceItem(
                AppIcons.star,
                AppColors.lakeBlue,
                'Lv. ${widget.playerLevel}',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _resourceItem(IconData icon, Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: AppTextStyles.labelSm.copyWith(
            fontFeatures: kTabularFigures,
          ),
        ),
      ],
    );
  }

  Widget _buildUtilityRail() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: Colors.white),
        boxShadow: AppColors.elevatedShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedIconButton(
            icon: AppIcons.settings,
            label: 'Settings',
            background: AppColors.surfaceContainerLow,
            foreground: AppColors.onSurface,
            size: 40,
            onTap: widget.onOpenSettings,
          ),
          const SizedBox(height: 8),
          AnimatedIconButton(
            icon: AppIcons.backpack,
            label: 'Inventory',
            background: AppColors.skyTint,
            foreground: AppColors.onSurface,
            size: 40,
            badgeCount: widget.inventoryCount,
            showDot: widget.inventoryCount == 0,
            bounceTrigger: widget.inventoryCount,
            onTap: widget.onOpenInventory,
          ),
          const SizedBox(height: 8),
          AnimatedIconButton(
            icon: AppIcons.emojiEvents,
            label: 'Achievements',
            background: AppColors.butterYellow,
            foreground: AppColors.onSurface,
            size: 40,
            onTap: widget.onOpenHistory,
          ),
          const SizedBox(height: 8),
          AnimatedIconButton(
            icon: AppIcons.menuBook,
            label: 'Monster Dex',
            background: AppColors.primaryContainer,
            foreground: AppColors.onPrimaryContainer,
            size: 40,
            showDot: true,
            onTap: widget.onOpenDex,
          ),
          const SizedBox(height: 8),
          AnimatedIconButton(
            icon: AppIcons.storefront,
            label: 'Shop',
            background: AppColors.secondaryContainer,
            foreground: AppColors.onSecondaryContainer,
            size: 40,
            onTap: widget.onOpenShop,
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryButton({
    required IconData icon,
    required bool selected,
    required String label,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: Pressable(
          onTap: onTap,
          child: AnimatedContainer(
            duration: AppDurations.micro,
            curve: AppCurves.easeOut,
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? AppColors.primary : Colors.transparent,
                width: 2,
              ),
              boxShadow: selected
                  ? AppColors.elevatedShadow
                  : AppColors.cardShadow,
            ),
            child: Icon(
              icon,
              size: 22,
              color: selected
                  ? AppColors.primary
                  : AppColors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

/// Light pastel shop sheet opened from the hub rail.
/// Consumables are stored in the inventory and used from the Inventory sheet.
Future<void> showShopSheet(
  BuildContext context, {
  required int Function() getGold,
  required int Function() getWeaponLevel,
  required int Function() getBonusWeaponDamage,
  required int Function() getWeaponUpgradeCost,
  required int Function() getRagePotions,
  required int Function() getWisdomElixirs,
  required int Function() getMeteorScrolls,
  required Future<void> Function() onBuyWeaponUpgrade,
  required Future<void> Function() onBuyRagePotion,
  required Future<void> Function() onBuyWisdomElixir,
  required Future<void> Function() onBuyMeteorScroll,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _ShopSheet(
      getGold: getGold,
      getWeaponLevel: getWeaponLevel,
      getBonusWeaponDamage: getBonusWeaponDamage,
      getWeaponUpgradeCost: getWeaponUpgradeCost,
      getRagePotions: getRagePotions,
      getWisdomElixirs: getWisdomElixirs,
      getMeteorScrolls: getMeteorScrolls,
      onBuyWeaponUpgrade: onBuyWeaponUpgrade,
      onBuyRagePotion: onBuyRagePotion,
      onBuyWisdomElixir: onBuyWisdomElixir,
      onBuyMeteorScroll: onBuyMeteorScroll,
    ),
  );
}

class _ShopSheet extends StatefulWidget {
  final int Function() getGold;
  final int Function() getWeaponLevel;
  final int Function() getBonusWeaponDamage;
  final int Function() getWeaponUpgradeCost;
  final int Function() getRagePotions;
  final int Function() getWisdomElixirs;
  final int Function() getMeteorScrolls;
  final Future<void> Function() onBuyWeaponUpgrade;
  final Future<void> Function() onBuyRagePotion;
  final Future<void> Function() onBuyWisdomElixir;
  final Future<void> Function() onBuyMeteorScroll;

  const _ShopSheet({
    required this.getGold,
    required this.getWeaponLevel,
    required this.getBonusWeaponDamage,
    required this.getWeaponUpgradeCost,
    required this.getRagePotions,
    required this.getWisdomElixirs,
    required this.getMeteorScrolls,
    required this.onBuyWeaponUpgrade,
    required this.onBuyRagePotion,
    required this.onBuyWisdomElixir,
    required this.onBuyMeteorScroll,
  });

  @override
  State<_ShopSheet> createState() => _ShopSheetState();
}

class _ShopSheetState extends State<_ShopSheet> {
  Future<void> _run(Future<void> Function() action) async {
    await action();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final gold = widget.getGold();
    final weaponCost = widget.getWeaponUpgradeCost();

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.45,
      maxChildSize: 0.93,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.questBoard,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppRadius.xl),
            ),
          ),
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.outlineVariant,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.butterYellow,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: const Icon(
                      AppIcons.storefront,
                      color: AppColors.onSurface,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Adventurer Shop', style: AppTextStyles.headlineMd),
                        Text(
                          'Spend boss loot on upgrades and supplies.',
                          style: AppTextStyles.labelSm.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      boxShadow: AppColors.cardShadow,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          AppIcons.monetizationOn,
                          size: 14,
                          color: AppColors.coinGold,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          formatNumber(gold),
                          style: AppTextStyles.labelSm.copyWith(
                            fontFeatures: kTabularFigures,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'PERMANENT UPGRADE',
                  style: AppTextStyles.labelXs.copyWith(
                    color: AppColors.onSurfaceVariant,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              _ShopTile(
                icon: AppIcons.swords,
                tint: AppColors.primaryContainer,
                iconColor: AppColors.onPrimaryContainer,
                title:
                    'Sharpen Blade (Lv.${widget.getWeaponLevel() + 1} → Lv.${widget.getWeaponLevel() + 2})',
                description:
                    'Adds +5 permanent damage to every quest. Current bonus: +${widget.getBonusWeaponDamage()} DMG.',
                price: weaponCost,
                label: 'Upgrade',
                enabled: gold >= weaponCost,
                onTap: () => _run(widget.onBuyWeaponUpgrade),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'CONSUMABLES (USE FROM INVENTORY)',
                  style: AppTextStyles.labelXs.copyWith(
                    color: AppColors.onSurfaceVariant,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              _ShopTile(
                icon: AppIcons.localFire,
                tint: AppColors.hardTint,
                iconColor: AppColors.coralHeart,
                title: 'Rage Potion (2x DMG)',
                description:
                    'Stored in Inventory. Use it during battle to double damage on your next quest.',
                price: 40,
                label: 'Buy',
                owned: widget.getRagePotions(),
                enabled: gold >= 40,
                onTap: () => _run(widget.onBuyRagePotion),
              ),
              _ShopTile(
                icon: AppIcons.autoAwesome,
                tint: AppColors.butterYellow,
                iconColor: AppColors.tertiary,
                title: 'Wisdom Elixir (2x EXP)',
                description:
                    'Stored in Inventory. Use it during battle to double EXP from your next quest.',
                price: 35,
                label: 'Buy',
                owned: widget.getWisdomElixirs(),
                enabled: gold >= 35,
                onTap: () => _run(widget.onBuyWisdomElixir),
              ),
              _ShopTile(
                icon: AppIcons.bolt,
                tint: AppColors.mysticPurple.withValues(alpha: 0.18),
                iconColor: AppColors.mysticPurple,
                title: 'Meteor Scroll (-50 HP Boss)',
                description:
                    'Stored in Inventory. Use it during battle to strike the boss for 50 HP instantly.',
                price: 65,
                label: 'Buy',
                owned: widget.getMeteorScrolls(),
                enabled: gold >= 65,
                onTap: () => _run(widget.onBuyMeteorScroll),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ShopTile extends StatelessWidget {
  final IconData icon;
  final Color tint;
  final Color iconColor;
  final String title;
  final String description;
  final int price;
  final String label;
  final int owned;
  final bool enabled;
  final VoidCallback onTap;

  const _ShopTile({
    required this.icon,
    required this.tint,
    required this.iconColor,
    required this.title,
    required this.description,
    required this.price,
    required this.label,
    this.owned = 0,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        boxShadow: AppColors.cardShadow,
      ),
      child: Row(
        children: [
          IconPop(
            trigger: owned,
            enabled: motionEnabled(context),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: tint,
                borderRadius: BorderRadius.circular(AppRadius.base),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.labelLg),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: AppTextStyles.labelXs.copyWith(
                    color: AppColors.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 3,
                  runSpacing: 3,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Icon(
                      AppIcons.monetizationOn,
                      size: 12,
                      color: enabled ? AppColors.coinGold : AppColors.mutedGray,
                    ),
                    Text(
                      '$price Gold',
                      style: AppTextStyles.labelXs.copyWith(
                        color: enabled
                            ? AppColors.onSurface
                            : AppColors.coralHeart,
                        fontFeatures: kTabularFigures,
                      ),
                    ),
                    if (owned > 0)
                      Container(
                        margin: const EdgeInsets.only(left: 4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: tint,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(
                          'Owned: $owned',
                          style: AppTextStyles.labelXs.copyWith(
                            color: AppColors.onSurface,
                            fontFeatures: kTabularFigures,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          AnimatedCTA(
            label: label,
            onTap: enabled ? onTap : null,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            radius: AppRadius.pill,
          ),
        ],
      ),
    );
  }
}

/// Inventory sheet — lists owned potions/scrolls and lets the player use them
/// during battle from the Arena or the Hub.
Future<void> showInventorySheet(
  BuildContext context, {
  required int Function() getRagePotions,
  required int Function() getWisdomElixirs,
  required int Function() getMeteorScrolls,
  required bool Function() isRageActive,
  required bool Function() isWisdomActive,
  required Future<void> Function() onUseRagePotion,
  required Future<void> Function() onUseWisdomElixir,
  required Future<void> Function() onUseMeteorScroll,
  VoidCallback? onOpenShop,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _InventorySheet(
      getRagePotions: getRagePotions,
      getWisdomElixirs: getWisdomElixirs,
      getMeteorScrolls: getMeteorScrolls,
      isRageActive: isRageActive,
      isWisdomActive: isWisdomActive,
      onUseRagePotion: onUseRagePotion,
      onUseWisdomElixir: onUseWisdomElixir,
      onUseMeteorScroll: onUseMeteorScroll,
      onOpenShop: onOpenShop,
    ),
  );
}

class _InventorySheet extends StatefulWidget {
  final int Function() getRagePotions;
  final int Function() getWisdomElixirs;
  final int Function() getMeteorScrolls;
  final bool Function() isRageActive;
  final bool Function() isWisdomActive;
  final Future<void> Function() onUseRagePotion;
  final Future<void> Function() onUseWisdomElixir;
  final Future<void> Function() onUseMeteorScroll;
  final VoidCallback? onOpenShop;

  const _InventorySheet({
    required this.getRagePotions,
    required this.getWisdomElixirs,
    required this.getMeteorScrolls,
    required this.isRageActive,
    required this.isWisdomActive,
    required this.onUseRagePotion,
    required this.onUseWisdomElixir,
    required this.onUseMeteorScroll,
    this.onOpenShop,
  });

  @override
  State<_InventorySheet> createState() => _InventorySheetState();
}

class _InventorySheetState extends State<_InventorySheet> {
  Future<void> _run(Future<void> Function() action) async {
    await action();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final rage = widget.getRagePotions();
    final wisdom = widget.getWisdomElixirs();
    final meteor = widget.getMeteorScrolls();
    final total = rage + wisdom + meteor;

    return DraggableScrollableSheet(
      initialChildSize: 0.64,
      minChildSize: 0.42,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.questBoard,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppRadius.xl),
            ),
          ),
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.outlineVariant,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.skyTint,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: const Icon(
                      AppIcons.backpack,
                      color: AppColors.onSurface,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Inventory', style: AppTextStyles.headlineMd),
                        Text(
                          'Pakai item saat bertarung di Arena.',
                          style: AppTextStyles.labelSm.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      boxShadow: AppColors.cardShadow,
                    ),
                    child: Text(
                      '$total item',
                      style: AppTextStyles.labelSm.copyWith(
                        fontFeatures: kTabularFigures,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (total == 0)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    boxShadow: AppColors.cardShadow,
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        AppIcons.backpack,
                        size: 34,
                        color: AppColors.mutedGray,
                      ),
                      const SizedBox(height: 8),
                      Text('Inventory kosong', style: AppTextStyles.titleMd),
                      const SizedBox(height: 4),
                      Text(
                        'Beli potion atau scroll di Shop, lalu pakai di sini saat bertarung.',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.labelSm.copyWith(
                          color: AppColors.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                _InventoryTile(
                  icon: AppIcons.localFire,
                  tint: AppColors.hardTint,
                  iconColor: AppColors.coralHeart,
                  title: 'Rage Potion',
                  description:
                      '2x DMG untuk quest berikutnya. Aktif: ${widget.isRageActive() ? 'Ya' : 'Tidak'}.',
                  count: rage,
                  actionLabel: widget.isRageActive() ? 'Active' : 'Use',
                  enabled: rage > 0 && !widget.isRageActive(),
                  onTap: () => _run(widget.onUseRagePotion),
                ),
                _InventoryTile(
                  icon: AppIcons.autoAwesome,
                  tint: AppColors.butterYellow,
                  iconColor: AppColors.tertiary,
                  title: 'Wisdom Elixir',
                  description:
                      '2x EXP untuk quest berikutnya. Aktif: ${widget.isWisdomActive() ? 'Ya' : 'Tidak'}.',
                  count: wisdom,
                  actionLabel: widget.isWisdomActive() ? 'Active' : 'Use',
                  enabled: wisdom > 0 && !widget.isWisdomActive(),
                  onTap: () => _run(widget.onUseWisdomElixir),
                ),
                _InventoryTile(
                  icon: AppIcons.bolt,
                  tint: AppColors.mysticPurple.withValues(alpha: 0.18),
                  iconColor: AppColors.mysticPurple,
                  title: 'Meteor Scroll',
                  description:
                      'Serangan instan -50 HP ke Boss tanpa menyelesaikan quest.',
                  count: meteor,
                  actionLabel: 'Use',
                  enabled: meteor > 0,
                  onTap: () => _run(widget.onUseMeteorScroll),
                ),
              ],
              if (widget.onOpenShop != null) ...[
                const SizedBox(height: 8),
                AnimatedCTA(
                  label: 'Buka Shop',
                  icon: AppIcons.storefront,
                  expanded: true,
                  background: AppColors.secondary,
                  onTap: () {
                    Navigator.pop(context);
                    Future<void>.delayed(
                      const Duration(milliseconds: 180),
                      () => widget.onOpenShop?.call(),
                    );
                  },
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _InventoryTile extends StatelessWidget {
  final IconData icon;
  final Color tint;
  final Color iconColor;
  final String title;
  final String description;
  final int count;
  final String actionLabel;
  final bool enabled;
  final VoidCallback onTap;

  const _InventoryTile({
    required this.icon,
    required this.tint,
    required this.iconColor,
    required this.title,
    required this.description,
    required this.count,
    required this.actionLabel,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        boxShadow: AppColors.cardShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(AppRadius.base),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        style: AppTextStyles.labelLg,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: count > 0
                            ? tint
                            : AppColors.surfaceContainer,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text(
                        'x$count',
                        style: AppTextStyles.labelXs.copyWith(
                          fontFeatures: kTabularFigures,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: AppTextStyles.labelXs.copyWith(
                    color: AppColors.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          AnimatedCTA(
            label: actionLabel,
            onTap: enabled ? onTap : null,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            radius: AppRadius.pill,
          ),
        ],
      ),
    );
  }
}

/// Monster Dex sheet — showcases the clay boss roster.
Future<void> showBossDexSheet(
  BuildContext context, {
  required List<BossProfile> roster,
  required int bossLevel,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      final current = roster[(bossLevel - 1) % roster.length];
      return Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.82,
        ),
        decoration: const BoxDecoration(
          color: AppColors.questBoard,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.outlineVariant,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: const Icon(
                    AppIcons.menuBook,
                    color: AppColors.onPrimaryContainer,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Monster Dex', style: AppTextStyles.headlineMd),
                      Text(
                        'Each boss is weak to one quest type — hit it for 2x DMG.',
                        style: AppTextStyles.labelSm.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: roster.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final boss = roster[index];
                  final isCurrent = boss.name == current.name;
                  return Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(
                        color: isCurrent
                            ? AppColors.primary
                            : Colors.transparent,
                        width: 1.6,
                      ),
                      boxShadow: AppColors.cardShadow,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: boss.color.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(AppRadius.base),
                          ),
                          child: Image.asset(
                            boss.asset,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      boss.name,
                                      style: AppTextStyles.titleMd,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (isCurrent) ...[
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.pill,
                                        ),
                                      ),
                                      child: Text(
                                        'NOW',
                                        style: AppTextStyles.labelXs.copyWith(
                                          color: AppColors.onPrimary,
                                          fontSize: 9,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Stage: ${boss.stageName}',
                                style: AppTextStyles.labelSm.copyWith(
                                  color: AppColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: boss.weakness.chipColor,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            'Weak 2x ${boss.weakness.label}',
                            style: AppTextStyles.labelXs,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      );
    },
  );
}
