import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/boss_profile.dart';
import '../models/quest.dart';
import '../models/sage_avatar.dart';
import '../theme/animations.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// ChronoQuest — Battle Arena & Active Quests.
/// 1:1 recreation of the "battle_arena_active_quests" reference screen.
class ArenaTab extends StatefulWidget {
  final BossProfile boss;
  final int bossLevel;
  final int bossCurrentHp;
  final int bossMaxHp;
  final int currentBossGoldReward;
  final int weaponLevel;
  final int bonusWeaponDamage;
  final int playerLevel;
  final SageAvatar sageAvatar;
  final int inventoryCount;
  final int heroAtk;
  final int playerMaxLp;
  final bool isRageActive;
  final bool isWisdomActive;
  final bool weaknessRule;
  final List<Quest> activeQuests;
  final String? lockedQuestId;
  final String? spinningHighlightId;
  final bool isSpinning;
  final int critRollsUsed;
  final int maxCritRolls;
  final int hits;
  final int damageEventId;
  final int lastDamage;
  final bool lastDamageCritical;
  final bool lastDamageWeakness;
  final VoidCallback onSpinRoulette;
  final VoidCallback onAddQuest;
  final VoidCallback onOpenUpgrade;
  final VoidCallback onOpenSage;
  final VoidCallback onOpenInventory;
  final ValueChanged<Quest> onCompleteQuest;
  final ValueChanged<Quest> onDeleteQuest;
  final int Function(Quest) calculateDamage;
  final bool isAppsLocked;
  final int blockedAppsCount;
  final VoidCallback? onOpenAppBlocker;

  const ArenaTab({
    super.key,
    required this.boss,
    required this.bossLevel,
    required this.bossCurrentHp,
    required this.bossMaxHp,
    required this.currentBossGoldReward,
    required this.weaponLevel,
    required this.bonusWeaponDamage,
    required this.playerLevel,
    required this.sageAvatar,
    required this.inventoryCount,
    required this.heroAtk,
    required this.playerMaxLp,
    required this.isRageActive,
    required this.isWisdomActive,
    required this.weaknessRule,
    required this.activeQuests,
    required this.lockedQuestId,
    required this.spinningHighlightId,
    required this.isSpinning,
    required this.critRollsUsed,
    this.maxCritRolls = 2,
    required this.hits,
    required this.damageEventId,
    required this.lastDamage,
    required this.lastDamageCritical,
    required this.lastDamageWeakness,
    required this.onSpinRoulette,
    required this.onAddQuest,
    required this.onOpenUpgrade,
    required this.onOpenSage,
    required this.onOpenInventory,
    required this.onCompleteQuest,
    required this.onDeleteQuest,
    required this.calculateDamage,
    this.isAppsLocked = false,
    this.blockedAppsCount = 0,
    this.onOpenAppBlocker,
  });

  @override
  State<ArenaTab> createState() => _ArenaTabState();
}

class _ArenaTabState extends State<ArenaTab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambient;
  final List<_FloatingHit> _floatingHits = [];
  int _hitSeq = 0;
  final List<Timer> _hitTimers = [];
  bool _heroAttacking = false;
  bool _bossHurt = false;
  Timer? _poseTimer;

  @override
  void initState() {
    super.initState();
    _ambient = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    );
    if (!kTestEnvironment) _ambient.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(ArenaTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.boss.name != oldWidget.boss.name) {
      _poseTimer?.cancel();
      _heroAttacking = false;
      _bossHurt = false;
    }
    if (widget.damageEventId != oldWidget.damageEventId &&
        widget.lastDamage > 0) {
      _poseTimer?.cancel();
      setState(() {
        _heroAttacking = true;
        _bossHurt = true;
      });
      _poseTimer = Timer(const Duration(milliseconds: 700), () {
        if (!mounted) return;
        setState(() {
          _heroAttacking = false;
          _bossHurt = false;
        });
      });
      final id = _hitSeq++;
      setState(() {
        _floatingHits.add(
          _FloatingHit(
            id: id,
            amount: widget.lastDamage,
            critical: widget.lastDamageCritical,
            weakness: widget.lastDamageWeakness,
          ),
        );
      });
      final timer = Timer(const Duration(milliseconds: 900), () {
        if (!mounted) return;
        setState(() {
          _floatingHits.removeWhere((h) => h.id == id);
        });
      });
      _hitTimers.add(timer);
    }
  }

  @override
  void dispose() {
    _poseTimer?.cancel();
    for (final t in _hitTimers) {
      t.cancel();
    }
    _ambient.dispose();
    super.dispose();
  }

  String get _speech {
    if (widget.activeQuests.isEmpty) {
      return '“No quests on the board? Then I win by default!”';
    }
    final ratio = widget.bossMaxHp == 0
        ? 0.0
        : widget.bossCurrentHp / widget.bossMaxHp;
    if (ratio > 0.65) return '“Your tiny tasks won’t scratch me!”';
    if (ratio > 0.3) return '“Hmph! You are tougher than you look...”';
    return '“No! My ${widget.boss.name} shield is cracking...!”';
  }

  double get _stageProgress {
    if (widget.bossMaxHp == 0) return 0;
    return (widget.bossCurrentHp / widget.bossMaxHp).clamp(0.08, 1.0);
  }

  String get _multiplierLabel {
    if (widget.lockedQuestId != null) return 'x1.5';
    if (widget.isRageActive) return 'x2.0';
    return 'x1.0';
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final arenaHeight = (media.size.height * 0.42).clamp(300.0, 400.0);
    final bottomInset = media.padding.bottom;
    final normalMotion = motionEnabled(context);

    return ColoredBox(
      color: AppColors.questBoard,
      child: Stack(
        children: [
          Column(
            children: [
              SizedBox(
                height: arenaHeight + media.padding.top,
                child: _buildStage(context, arenaHeight, normalMotion),
              ),
              _StatStrip(
                lp: widget.playerMaxLp,
                maxLp: widget.playerMaxLp,
                atk: widget.heroAtk,
                bonusPercent: (widget.weaponLevel * 5) +
                    (widget.weaknessRule ? 20 : 0),
              ),
              Expanded(child: _buildBoard(context, bottomInset)),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 16 + bottomInset,
            child: Center(child: _buildDock()),
          ),
        ],
      ),
    );
  }

  Widget _buildStage(BuildContext context, double height, bool normalMotion) {
    final topInset = MediaQuery.paddingOf(context).top;
    final stage = Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.hardEdge,
      children: [
        // Sky gradient canvas behind the diorama (reference anchors the art to
        // the bottom edge at natural aspect, so the header floats over sky).
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.skyBlue,
                Color(0xFFDDE8E4),
                AppColors.warmCream,
              ],
              stops: [0.0, 0.55, 1.0],
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: ClipRect(
            child: AnimatedBuilder(
              animation: _ambient,
              builder: (context, child) {
                final t = normalMotion ? _ambient.value : 0.5;
                return Transform.scale(
                  scale: 1.03 + 0.012 * t,
                  child: Transform.translate(
                    offset: Offset((t - 0.5) * 6, (t - 0.5) * 2),
                    child: child,
                  ),
                );
              },
              child: Image.asset(
                'assets/images/arena_bg_clean.jpg',
                fit: BoxFit.fitWidth,
                width: double.infinity,
                alignment: Alignment.bottomCenter,
                gaplessPlayback: true,
              ),
            ),
          ),
        ),
        _buildSprites(context, normalMotion),
        // Floating damage numbers over the boss side
        ..._floatingHits.asMap().entries.map((entry) {
          final hit = entry.value;
          return Positioned(
            right: 58 + (entry.key % 3) * 16.0,
            bottom: 132 + (entry.key % 2) * 14.0,
            child: IgnorePointer(
              child: FloatingDamage(
                key: ValueKey('hit-${hit.id}'),
                amount: hit.amount,
                critical: hit.critical,
                weakness: hit.weakness,
              ),
            ),
          );
        }),
        Padding(
          padding: EdgeInsets.only(top: topInset),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: _buildStageHeader(),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: _buildArenaHud(),
                ),
              ),
            ],
          ),
        ),
      ],
    );

    return Wiggle(
      trigger: widget.damageEventId,
      amplitude: 5,
      child: SizedBox(height: height, child: stage),
    );
  }

  Widget _buildSprites(BuildContext context, bool normalMotion) {
    final width = MediaQuery.sizeOf(context).width;
    final unit = width.clamp(320.0, 520.0);
    final heroH = (unit * 0.34).clamp(104.0, 150.0);
    final bossH = (unit * 0.31).clamp(96.0, 140.0);
    const heroIdle = 'assets/images/hero_idle.png';
    const heroAttack = 'assets/images/hero_attack.png';
    const heroHurt = 'assets/images/hero_hurt.png';
    final hasFailedQuest = widget.activeQuests.any((q) => q.isFailed);
    final heroAsset = _heroAttacking
        ? heroAttack
        : (hasFailedQuest ? heroHurt : heroIdle);
    final bossAsset = _bossHurt ? widget.boss.hurtImage : widget.boss.asset;

    Widget poseImage(String asset, double height) {
      return AnimatedSwitcher(
        duration: normalMotion
            ? const Duration(milliseconds: 130)
            : Duration.zero,
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.94, end: 1).animate(
                CurvedAnimation(parent: animation, curve: AppCurves.easeOut),
              ),
              child: child,
            ),
          );
        },
        child: Image.asset(
          asset,
          key: ValueKey<String>(asset),
          height: height,
          fit: BoxFit.contain,
          gaplessPlayback: true,
        ),
      );
    }

    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: IgnorePointer(
        child: SizedBox(
          height: 190,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: unit * 0.055,
                bottom: unit * 0.175,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  curve: AppCurves.easeOut,
                  transform: Matrix4.translationValues(
                    _heroAttacking ? 16 : 0,
                    _heroAttacking ? -4 : 0,
                    0,
                  ),
                  child: Floaty(
                    enabled: normalMotion && !_heroAttacking,
                    amplitude: 3,
                    period: const Duration(milliseconds: 2800),
                    child: poseImage(heroAsset, heroH),
                  ),
                ),
              ),
              Positioned(
                right: unit * 0.055,
                bottom: unit * 0.17,
                child: Floaty(
                  enabled: normalMotion && !_bossHurt,
                  amplitude: 2.5,
                  period: const Duration(milliseconds: 3300),
                  child: poseImage(bossAsset, bossH),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStageHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              boxShadow: AppColors.elevatedShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Stage ${widget.bossLevel}: ${widget.boss.stageName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelLg,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      AppIcons.schedule,
                      size: 12,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 3),
                    _StageCountdown(
                      deadline: widget.activeQuests.isEmpty
                          ? null
                          : widget.activeQuests
                                .map((q) => q.deadline)
                                .reduce((a, b) => a.isBefore(b) ? a : b),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        child: SizedBox(
                          height: 8,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              const ColoredBox(
                                color: AppColors.surfaceContainer,
                              ),
                              TweenAnimationBuilder<double>(
                                tween: Tween<double>(end: _stageProgress),
                                duration: const Duration(milliseconds: 320),
                                curve: AppCurves.easeOut,
                                builder: (context, value, _) {
                                  return FractionallySizedBox(
                                    alignment: Alignment.centerLeft,
                                    widthFactor: value,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: AppColors.sageTeal,
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.pill,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 26,
                      height: 26,
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: widget.boss.color.withValues(alpha: 0.22),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Image.asset(
                        _bossHurt ? widget.boss.hurtImage : widget.boss.asset,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        AnimatedIconButton(
          icon: AppIcons.backpack,
          label: 'Inventory',
          background: AppColors.surface,
          foreground: AppColors.onSurface,
          size: 38,
          badgeCount: widget.inventoryCount,
          bounceTrigger: widget.inventoryCount,
          onTap: widget.onOpenInventory,
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.butterYellow,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: AppColors.elevatedShadow,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconPop(
                trigger: widget.hits,
                enabled: motionEnabled(context),
                child: const Icon(
                  AppIcons.bolt,
                  size: 13,
                  color: AppColors.coinGold,
                ),
              ),
              const SizedBox(width: 4),
              AnimatedSwitcher(
                duration: reduceMotion(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 200),
                transitionBuilder: (child, animation) => ScaleTransition(
                  scale: Tween<double>(begin: 0.85, end: 1).animate(animation),
                  child: FadeTransition(opacity: animation, child: child),
                ),
                child: Text(
                  'Hits: ${widget.hits}',
                  key: ValueKey('hits-${widget.hits}'),
                  style: AppTextStyles.labelSm,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildArenaHud() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Flexible(
          flex: 5,
          child: Align(
            alignment: Alignment.bottomLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 158),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(color: Colors.white),
                  boxShadow: AppColors.cardShadow,
                ),
                child: Row(
                  children: [
                    const Icon(
                      AppIcons.favorite,
                      size: 13,
                      color: AppColors.heroLp,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _AnimatedBar(
                        value: 1.0,
                        color: AppColors.heroLp,
                        height: 8,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${widget.playerMaxLp} LP',
                      style: AppTextStyles.labelXs.copyWith(
                        fontFeatures: kTabularFigures,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          flex: 6,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _SpeechBubble(text: _speech),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.skyTint,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(color: Colors.white),
                      boxShadow: AppColors.cardShadow,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          AppIcons.autoAwesome,
                          size: 11,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '2x ${widget.boss.weakness.label} Hit',
                          style: AppTextStyles.labelXs,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Flexible(
                        child: Container(
                          constraints: const BoxConstraints(minWidth: 132),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.95),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            border: Border.all(color: Colors.white),
                            boxShadow: AppColors.cardShadow,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      widget.boss.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.labelXs,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${formatNumber(widget.bossCurrentHp)} HP',
                                    style: AppTextStyles.labelXs.copyWith(
                                      fontFeatures: kTabularFigures,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              _AnimatedBar(
                                value: widget.bossMaxHp == 0
                                    ? 0
                                    : widget.bossCurrentHp / widget.bossMaxHp,
                                color: AppColors.coralHeart,
                                height: 8,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Tooltip(
                        message: widget.lockedQuestId != null
                            ? 'Crit target locked'
                            : 'Current damage multiplier',
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.multiplierGold,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: AppColors.cardShadow,
                          ),
                          child: Text(
                            _multiplierLabel,
                            style: AppTextStyles.labelSm.copyWith(
                              fontFeatures: kTabularFigures,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBoard(BuildContext context, double bottomInset) {
    final remainingRolls = (widget.maxCritRolls - widget.critRollsUsed).clamp(
      0,
      widget.maxCritRolls,
    );
    final lockedQuest = widget.activeQuests.cast<Quest?>().firstWhere(
      (q) => q?.id == widget.lockedQuestId,
      orElse: () => null,
    );
    final canSpin =
        !widget.isSpinning && lockedQuest == null && remainingRolls > 0;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.questBoard,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.xl),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F4A5568),
            blurRadius: 24,
            offset: Offset(0, -8),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          'Active Quests',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.headlineMd,
                        ),
                      ),
                      const SizedBox(width: 8),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        transitionBuilder: (child, animation) => ScaleTransition(
                          scale: Tween<double>(
                            begin: 0.8,
                            end: 1,
                          ).animate(animation),
                          child: child,
                        ),
                        child: Container(
                          key: ValueKey('count-${widget.activeQuests.length}'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainer,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            '${widget.activeQuests.length}',
                            style: AppTextStyles.labelXs.copyWith(
                              color: AppColors.onSurfaceVariant,
                              fontFeatures: kTabularFigures,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _buildCritRollPill(
                  canSpin: canSpin,
                  remainingRolls: remainingRolls,
                  locked: lockedQuest != null,
                ),
                const SizedBox(width: 8),
                Pressable(
                  onTap: widget.onAddQuest,
                  child: Semantics(
                    button: true,
                    label: 'Add quest',
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.25),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            AppIcons.add,
                            size: 15,
                            color: AppColors.onPrimary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Add',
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
          if (widget.isAppsLocked)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Pressable(
                onTap: widget.onOpenAppBlocker,
                pressedScale: 0.98,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.errorContainer,
                    borderRadius: BorderRadius.circular(AppRadius.base),
                    border: Border.all(
                      color: AppColors.error.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        AppIcons.lock,
                        color: AppColors.error,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          widget.blockedAppsCount > 0
                              ? '${widget.blockedAppsCount} aplikasi sandera terkunci! Selesaikan 1 quest untuk membuka.'
                              : 'Aplikasi sandera terkunci! Selesaikan 1 quest untuk membuka.',
                          style: AppTextStyles.labelSm.copyWith(
                            color: AppColors.onErrorContainer,
                          ),
                        ),
                      ),
                      const Icon(
                        AppIcons.chevronRight,
                        color: AppColors.error,
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Expanded(
            child: widget.activeQuests.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      12,
                      16,
                      112 + bottomInset,
                    ),
                    itemCount: widget.activeQuests.length,
                    itemBuilder: (context, index) {
                      final quest = widget.activeQuests[index];
                      final delayMs = math.min(index * 45, 270);
                      return FadeSlideIn(
                        key: ValueKey('quest-${quest.id}'),
                        delay: Duration(milliseconds: delayMs),
                        child: _QuestCard(
                          quest: quest,
                          baseDamage:
                              quest.difficulty.damage +
                              widget.bonusWeaponDamage,
                          isCrit: quest.id == widget.lockedQuestId,
                          isHighlighted:
                              quest.id == widget.spinningHighlightId,
                          isWeakness:
                              widget.weaknessRule &&
                              quest.difficulty == widget.boss.weakness,
                          onComplete: () => widget.onCompleteQuest(quest),
                          onDelete: quest.isFailed ||
                                  DateTime.now().isAfter(quest.deadline)
                              ? null
                              : () => widget.onDeleteQuest(quest),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCritRollPill({
    required bool canSpin,
    required int remainingRolls,
    required bool locked,
  }) {
    final label = widget.isSpinning
        ? 'Rolling...'
        : (locked ? 'Crit Locked' : 'Crit $remainingRolls/${widget.maxCritRolls} Roll');
    return Pressable(
      onTap: canSpin ? widget.onSpinRoulette : null,
      child: Opacity(
        opacity: canSpin ? 1 : 0.6,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(
              color: AppColors.outlineVariant.withValues(alpha: 0.55),
            ),
            boxShadow: AppColors.cardShadow,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                AppIcons.casino,
                size: 13,
                color: canSpin ? AppColors.coinGold : AppColors.mutedGray,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: AppTextStyles.labelXs.copyWith(
                  color: AppColors.onSurface,
                  fontFeatures: kTabularFigures,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 96),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Floaty(
              enabled: motionEnabled(context),
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.skyTint,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: const Icon(
                  AppIcons.autoAwesome,
                  color: AppColors.primary,
                  size: 28,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text('No active quests', style: AppTextStyles.titleMd),
            const SizedBox(height: 4),
            Text(
              'Tap Add to post a new quest on the board and strike the boss.',
              textAlign: TextAlign.center,
              style: AppTextStyles.labelSm.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDock() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: Colors.white),
        boxShadow: AppColors.floatShadow,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _DockButton(
            icon: AppIcons.upgrade,
            background: AppColors.secondaryContainer,
            foreground: AppColors.onSecondaryContainer,
            label: 'Upgrade',
            onTap: widget.onOpenUpgrade,
          ),
          const SizedBox(width: 16),
          _DockButton(
            icon: AppIcons.swords,
            background: AppColors.primary,
            foreground: AppColors.onPrimary,
            label: 'Battle',
            active: true,
            onTap: null,
          ),
          const SizedBox(width: 16),
          _DockButton(
            icon: AppIcons.autoAwesome,
            background: widget.sageAvatar.tint,
            foreground: AppColors.onSurface,
            label: 'Sage AI',
            showDot: true,
            avatarAsset: widget.sageAvatar.asset,
            onTap: widget.onOpenSage,
          ),
        ],
      ),
    );
  }
}

class _FloatingHit {
  final int id;
  final int amount;
  final bool critical;
  final bool weakness;

  const _FloatingHit({
    required this.id,
    required this.amount,
    required this.critical,
    required this.weakness,
  });
}

class _StageCountdown extends StatefulWidget {
  final DateTime? deadline;

  const _StageCountdown({this.deadline});

  @override
  State<_StageCountdown> createState() => _StageCountdownState();
}

class _StageCountdownState extends State<_StageCountdown> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      formatCountdown(widget.deadline),
      style: AppTextStyles.monoSm.copyWith(
        fontFeatures: kTabularFigures,
      ),
    );
  }
}

class _SpeechBubble extends StatelessWidget {
  final String text;

  const _SpeechBubble({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 6),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            constraints: const BoxConstraints(maxWidth: 176),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
              boxShadow: AppColors.elevatedShadow,
            ),
            child: AnimatedSwitcher(
              duration: reduceMotion(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 240),
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.94, end: 1).animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: AppCurves.easeOut,
                    ),
                  ),
                  alignment: Alignment.bottomRight,
                  child: child,
                ),
              ),
              child: Text(
                text,
                key: ValueKey(text),
                style: AppTextStyles.labelXs.copyWith(height: 1.35),
              ),
            ),
          ),
          Positioned(
            right: 28,
            bottom: -5,
            child: Transform.rotate(
              angle: math.pi / 4,
              child: Container(width: 11, height: 11, color: AppColors.surface),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedBar extends StatelessWidget {
  final double value;
  final Color color;
  final double height;

  const _AnimatedBar({
    required this.value,
    required this.color,
    this.height = 8,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: AppColors.surfaceContainer),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(end: value.clamp(0.0, 1.0)),
              duration: reduceMotion(context)
                  ? Duration.zero
                  : AppDurations.surfaceEnter,
              curve: AppCurves.surfaceEnter,
              builder: (context, animated, _) {
                return FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: animated,
                  child: Container(
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StatStrip extends StatelessWidget {
  final int lp;
  final int maxLp;
  final int atk;
  final int bonusPercent;

  const _StatStrip({
    required this.lp,
    required this.maxLp,
    required this.atk,
    required this.bonusPercent,
  });

  Widget _pill(IconData icon, Color color, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelXs.copyWith(
                fontFeatures: kTabularFigures,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.dividerCream,
        border: Border.symmetric(
          horizontal: BorderSide(
            color: AppColors.outlineVariant.withValues(alpha: 0.3),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _pill(
              AppIcons.favorite,
              AppColors.coralHeart,
              'LP $lp/$maxLp',
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _pill(AppIcons.swords, AppColors.sageTeal, 'ATK $atk'),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _pill(
              AppIcons.star,
              AppColors.coinGold,
              'Bonus +$bonusPercent%',
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestCard extends StatelessWidget {
  final Quest quest;
  final int baseDamage;
  final bool isCrit;
  final bool isHighlighted;
  final bool isWeakness;
  final VoidCallback onComplete;
  final VoidCallback? onDelete;

  const _QuestCard({
    required this.quest,
    required this.baseDamage,
    required this.isCrit,
    required this.isHighlighted,
    required this.isWeakness,
    required this.onComplete,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isOverdue = quest.isFailed || now.isAfter(quest.deadline);
    final isUrgent =
        !isOverdue && quest.deadline.difference(now).inMinutes < 30;
    final ringColor = quest.difficulty.color;

    return Pressable(
      onTap: onComplete,
      pressedScale: 0.98,
      child: AnimatedContainer(
        duration: AppDurations.micro,
        curve: AppCurves.easeOut,
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isHighlighted
              ? AppColors.butterYellow.withValues(alpha: 0.55)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: isCrit
                ? AppColors.coinGold
                : (isHighlighted
                      ? AppColors.coinGold
                      : Colors.transparent),
            width: 1.6,
          ),
          boxShadow: [
            ...AppColors.cardShadow,
            if (isHighlighted || isCrit)
              BoxShadow(
                color: AppColors.coinGold.withValues(alpha: 0.35),
                blurRadius: 16,
                spreadRadius: 1,
              ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Semantics(
              button: true,
              label: 'Complete ${quest.title}',
              child: Pressable(
                onTap: onComplete,
                pressedScale: 0.85,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isOverdue ? AppColors.error : ringColor,
                      width: 2,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    quest.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.titleMd,
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: quest.difficulty.chipColor,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(
                          '${quest.difficulty.label} • $baseDamage DMG',
                          style: AppTextStyles.labelXs.copyWith(
                            fontFeatures: kTabularFigures,
                          ),
                        ),
                      ),
                      if (isCrit)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            'CRIT 1.5x',
                            style: AppTextStyles.labelXs.copyWith(
                              color: AppColors.onPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      if (isWeakness)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.sageMint,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            'WEAK 2x',
                            style: AppTextStyles.labelXs.copyWith(
                              color: AppColors.onSecondaryContainer,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            AppIcons.schedule,
                            size: 12,
                            color: isUrgent
                                ? AppColors.coralHeart
                                : AppColors.onSurfaceVariant,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            isOverdue ? 'Overdue' : formatClock(quest.deadline),
                            style: AppTextStyles.labelXs.copyWith(
                              color: isUrgent
                                  ? AppColors.coralHeart
                                  : AppColors.onSurfaceVariant,
                              fontFeatures: kTabularFigures,
                            ),
                          ),
                        ],
                      ),
                      if (isOverdue)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.errorContainer,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            'TERLAMBAT',
                            style: AppTextStyles.labelXs.copyWith(
                              color: AppColors.onErrorContainer,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            Tooltip(
              message: onDelete == null
                  ? 'Overdue quests cannot be deleted'
                  : 'Delete quest',
              child: IconButton(
                onPressed: onDelete,
                iconSize: 18,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                color: AppColors.outline,
                disabledColor: AppColors.outlineVariant,
                icon: const Icon(AppIcons.delete),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DockButton extends StatelessWidget {
  final IconData icon;
  final Color background;
  final Color foreground;
  final String label;
  final bool active;
  final bool showDot;
  final String? avatarAsset;
  final VoidCallback? onTap;

  const _DockButton({
    required this.icon,
    required this.background,
    required this.foreground,
    required this.label,
    this.active = false,
    this.showDot = false,
    this.avatarAsset,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final size = active ? 56.0 : 46.0;
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        selected: active,
        label: label,
        child: Pressable(
          onTap: onTap,
          child: SizedBox(
            width: size,
            height: size,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                if (active)
                  Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                    transform: Matrix4.diagonal3Values(1.14, 1.14, 1),
                  ),
                Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: background,
                    shape: BoxShape.circle,
                    border: avatarAsset != null
                        ? Border.all(color: Colors.white, width: 2)
                        : null,
                    boxShadow: active ? AppColors.primaryShadow : null,
                  ),
                  clipBehavior: avatarAsset != null
                      ? Clip.antiAlias
                      : Clip.none,
                  child: avatarAsset != null
                      ? Padding(
                          padding: const EdgeInsets.all(2),
                          child: ClipOval(
                            child: Image.asset(
                              avatarAsset!,
                              fit: BoxFit.cover,
                            ),
                          ),
                        )
                      : Icon(
                          icon,
                          size: active ? 23 : 19,
                          color: foreground,
                        ),
                ),
                if (showDot)
                  Positioned(
                    top: 2,
                    right: 2,
                    child: Container(
                      width: 11,
                      height: 11,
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
