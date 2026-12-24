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
  final int playerMaxLp;
  final int weaponLevel;
  final int armorLevel;
  final int bonusWeaponDamage;
  final int weaponUpgradeCost;
  final int armorUpgradeCost;
  final int activeQuestCount;
  final bool isRageActive;
  final bool isWisdomActive;
  final VoidCallback onLevelUpWeapon;
  final VoidCallback onLevelUpArmor;
  final VoidCallback onOpenBattle;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenHistory;
  final VoidCallback onOpenShop;
  final VoidCallback onOpenDex;

  const HeroHubTab({
    super.key,
    required this.gold,
    required this.gems,
    required this.playerLevel,
    required this.playerMaxLp,
    required this.weaponLevel,
    required this.armorLevel,
    required this.bonusWeaponDamage,
    required this.weaponUpgradeCost,
    required this.armorUpgradeCost,
    required this.activeQuestCount,
    required this.isRageActive,
    required this.isWisdomActive,
    required this.onLevelUpWeapon,
    required this.onLevelUpArmor,
    required this.onOpenBattle,
    required this.onOpenSettings,
    required this.onOpenHistory,
    required this.onOpenShop,
    required this.onOpenDex,
  });

  @override
  State<HeroHubTab> createState() => _HeroHubTabState();
}

class _HeroHubTabState extends State<HeroHubTab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambient;
  bool _armorSelected = false;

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

    final isWeapon = !_armorSelected;
    final itemLevel = (isWeapon ? widget.weaponLevel : widget.armorLevel) + 1;
    final cost = isWeapon
        ? widget.weaponUpgradeCost
        : widget.armorUpgradeCost;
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
                        selected: isWeapon,
                        label: 'Weapon Upgrades',
                        onTap: () => setState(() => _armorSelected = false),
                      ),
                      const SizedBox(width: 16),
                      _buildCategoryButton(
                        icon: AppIcons.shield,
                        selected: _armorSelected,
                        label: 'Armor Upgrades',
                        onTap: () => setState(() => _armorSelected = true),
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
                                AnimatedSwitcher(
                                  duration: noMotion
                                      ? Duration.zero
                                      : AppDurations.surfaceEnter,
                                  transitionBuilder: (child, animation) =>
                                      ScaleTransition(
                                        scale: Tween<double>(
                                          begin: 0.85,
                                          end: 1,
                                        ).animate(animation),
                                        child: child,
                                      ),
                                  child: Container(
                                    key: ValueKey('icon-$_armorSelected'),
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryContainer,
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.md,
                                      ),
                                      boxShadow: AppColors.cardShadow,
                                    ),
                                    child: Icon(
                                      isWeapon
                                          ? AppIcons.swords
                                          : AppIcons.shield,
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
                              child: AnimatedSwitcher(
                                duration: noMotion
                                    ? Duration.zero
                                    : AppDurations.surfaceEnter,
                                transitionBuilder: (child, animation) =>
                                    FadeTransition(
                                      opacity: animation,
                                      child: SlideTransition(
                                        position: Tween<Offset>(
                                          begin: const Offset(0.08, 0),
                                          end: Offset.zero,
                                        ).animate(animation),
                                        child: child,
                                      ),
                                    ),
                                child: Column(
                                  key: ValueKey('info-$_armorSelected'),
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      isWeapon
                                          ? 'Oakwood Blade'
                                          : 'Mossweave Tunic',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.titleMd,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      isWeapon
                                          ? '▲ +5 DMG / +10 LP'
                                          : '▲ +15 LP / +4 DEF',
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
                            ),
                            const SizedBox(width: 10),
                            Pressable(
                              onTap: canAfford
                                  ? (isWeapon
                                        ? widget.onLevelUpWeapon
                                        : widget.onLevelUpArmor)
                                  : null,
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
              const Icon(
                AppIcons.monetizationOn,
                size: 20,
                color: AppColors.coinGold,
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
                AppIcons.favorite,
                AppColors.coralHeart,
                '${widget.playerMaxLp} LP',
              ),
              const SizedBox(width: 12),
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
          _RailButton(
            icon: AppIcons.settings,
            background: AppColors.surfaceContainerLow,
            foreground: AppColors.onSurface,
            tooltip: 'Settings',
            onTap: widget.onOpenSettings,
          ),
          const SizedBox(height: 8),
          _RailButton(
            icon: AppIcons.backpack,
            background: AppColors.skyTint,
            foreground: AppColors.onSurface,
            tooltip: 'Inventory',
            showDot: true,
            onTap: widget.onOpenShop,
          ),
          const SizedBox(height: 8),
          _RailButton(
            icon: AppIcons.emojiEvents,
            background: AppColors.butterYellow,
            foreground: AppColors.onSurface,
            tooltip: 'Achievements',
            onTap: widget.onOpenHistory,
          ),
          const SizedBox(height: 8),
          _RailButton(
            icon: AppIcons.menuBook,
            background: AppColors.primaryContainer,
            foreground: AppColors.onPrimaryContainer,
            tooltip: 'Monster Dex',
            showDot: true,
            onTap: widget.onOpenDex,
          ),
          const SizedBox(height: 8),
          _RailButton(
            icon: AppIcons.storefront,
            background: AppColors.secondaryContainer,
            foreground: AppColors.onSecondaryContainer,
            tooltip: 'Shop',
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

class _RailButton extends StatelessWidget {
  final IconData icon;
  final Color background;
  final Color foreground;
  final String tooltip;
  final bool showDot;
  final VoidCallback onTap;

  const _RailButton({
    required this.icon,
    required this.background,
    required this.foreground,
    required this.tooltip,
    this.showDot = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: Pressable(
          onTap: onTap,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: background,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 19, color: foreground),
                ),
                if (showDot)
                  Positioned(
                    top: 1,
                    right: 1,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: AppColors.coralHeart,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Light pastel shop sheet opened from the hub rail (consumables + weapon).
Future<void> showShopSheet(
  BuildContext context, {
  required int Function() getGold,
  required int Function() getWeaponLevel,
  required int Function() getBonusWeaponDamage,
  required int Function() getWeaponUpgradeCost,
  required bool Function() getRageActive,
  required bool Function() getWisdomActive,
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
      getRageActive: getRageActive,
      getWisdomActive: getWisdomActive,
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
  final bool Function() getRageActive;
  final bool Function() getWisdomActive;
  final Future<void> Function() onBuyWeaponUpgrade;
  final Future<void> Function() onBuyRagePotion;
  final Future<void> Function() onBuyWisdomElixir;
  final Future<void> Function() onBuyMeteorScroll;

  const _ShopSheet({
    required this.getGold,
    required this.getWeaponLevel,
    required this.getBonusWeaponDamage,
    required this.getWeaponUpgradeCost,
    required this.getRageActive,
    required this.getWisdomActive,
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
      initialChildSize: 0.74,
      minChildSize: 0.45,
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
                          'Spend boss loot on upgrades and spells.',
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
                  'SUPPORT SPELLS (ONE USE)',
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
                    'Doubles total damage on your next quest. Stacks with Crit Roulette.',
                price: 40,
                label: widget.getRageActive() ? 'Active' : 'Buy',
                enabled: !widget.getRageActive() && gold >= 40,
                onTap: () => _run(widget.onBuyRagePotion),
              ),
              _ShopTile(
                icon: AppIcons.autoAwesome,
                tint: AppColors.butterYellow,
                iconColor: AppColors.tertiary,
                title: 'Wisdom Elixir (2x EXP)',
                description:
                    'Doubles EXP from your next quest so the hero levels up faster.',
                price: 35,
                label: widget.getWisdomActive() ? 'Active' : 'Buy',
                enabled: !widget.getWisdomActive() && gold >= 35,
                onTap: () => _run(widget.onBuyWisdomElixir),
              ),
              _ShopTile(
                icon: AppIcons.bolt,
                tint: AppColors.mysticPurple.withValues(alpha: 0.18),
                iconColor: AppColors.mysticPurple,
                title: 'Meteor Scroll (-50 HP Boss)',
                description:
                    'Strikes the boss for 50 HP instantly without finishing a quest.',
                price: 65,
                label: 'Use',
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
                Row(
                  children: [
                    Icon(
                      AppIcons.monetizationOn,
                      size: 12,
                      color: enabled ? AppColors.coinGold : AppColors.mutedGray,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '$price Gold',
                      style: AppTextStyles.labelXs.copyWith(
                        color: enabled
                            ? AppColors.onSurface
                            : AppColors.coralHeart,
                        fontFeatures: kTabularFigures,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Pressable(
            onTap: enabled ? onTap : null,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: enabled ? AppColors.primary : AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text(
                label,
                style: AppTextStyles.labelSm.copyWith(
                  color: enabled ? AppColors.onPrimary : AppColors.mutedGray,
                ),
              ),
            ),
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
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.base),
                          child: Image.asset(
                            boss.asset,
                            width: 52,
                            height: 52,
                            fit: BoxFit.cover,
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

