import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../models/boss_profile.dart';
import '../theme/animations.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

Future<void> showBossDefeatedDialog(
  BuildContext context, {
  required BossProfile defeatedBoss,
  required int defeatedLevel,
  required int earnedGold,
  required BossProfile nextBoss,
  required int nextBossLevel,
  required int nextBossMaxHp,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Boss defeated',
    barrierColor: const Color(0x664A5568),
    transitionDuration: AppDurations.surfaceEnter,
    pageBuilder: (context, animation, secondaryAnimation) {
      return Center(
        child: _BossDefeatedCard(
          defeatedBoss: defeatedBoss,
          defeatedLevel: defeatedLevel,
          earnedGold: earnedGold,
          nextBoss: nextBoss,
          nextBossLevel: nextBossLevel,
          nextBossMaxHp: nextBossMaxHp,
        ),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: AppCurves.easeOut,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class _BossDefeatedCard extends StatelessWidget {
  final BossProfile defeatedBoss;
  final int defeatedLevel;
  final int earnedGold;
  final BossProfile nextBoss;
  final int nextBossLevel;
  final int nextBossMaxHp;

  const _BossDefeatedCard({
    required this.defeatedBoss,
    required this.defeatedLevel,
    required this.earnedGold,
    required this.nextBoss,
    required this.nextBossLevel,
    required this.nextBossMaxHp,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  Floaty(
                    enabled: motionEnabled(context),
                    amplitude: 4,
                    child: Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: AppColors.butterYellow,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: AppColors.elevatedShadow,
                      ),
                      clipBehavior: Clip.antiAlias,
                      padding: const EdgeInsets.all(8),
                      child: Image.asset(
                        defeatedBoss.asset,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  ..._confetti(),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'BOSS DEFEATED!',
                style: AppTextStyles.headlineLg.copyWith(
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Kamu berhasil menumbangkan Lv.$defeatedLevel ${defeatedBoss.name}!',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.butterYellow.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: AppColors.coinGold.withValues(alpha: 0.6),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      AppIcons.monetizationOn,
                      color: AppColors.coinGold,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Loot Didapat: +${formatNumber(earnedGold)} Gold',
                      style: AppTextStyles.labelLg.copyWith(
                        color: AppColors.onTertiaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.questBoard,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: nextBoss.color.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(AppRadius.base),
                      ),
                      child: Image.asset(
                        nextBoss.asset,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Boss berikutnya',
                            style: AppTextStyles.labelXs.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            'Lv.$nextBossLevel ${nextBoss.name} ($nextBossMaxHp HP)',
                            style: AppTextStyles.labelSm,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Lanjut Bertarung'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _confetti() {
    const colors = [
      AppColors.coralHeart,
      AppColors.skyBlue,
      AppColors.sageTeal,
      AppColors.coinGold,
      AppColors.mysticPurple,
    ];
    return List.generate(10, (i) {
      final angle = (i / 10) * math.pi * 2;
      final radius = 62.0 + (i % 3) * 6;
      return Positioned(
        left: 48 + math.cos(angle) * radius - 3,
        top: 48 + math.sin(angle) * radius - 3,
        child: Transform.rotate(
          angle: angle,
          child: Container(
            width: 6,
            height: 10,
            decoration: BoxDecoration(
              color: colors[i % colors.length],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      );
    });
  }
}
