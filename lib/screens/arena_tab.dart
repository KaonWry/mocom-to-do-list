import 'package:flutter/material.dart';

import '../models/boss_profile.dart';
import '../models/quest.dart';
import '../utils/formatters.dart';
import '../widgets/boss_card.dart';
import '../widgets/roulette_banner.dart';

class ArenaTab extends StatelessWidget {
  final BossProfile boss;
  final int bossLevel;
  final int bossCurrentHp;
  final int bossMaxHp;
  final int currentBossGoldReward;
  final int weaponLevel;
  final int bonusWeaponDamage;
  final bool isRageActive;
  final bool isWisdomActive;
  final List<Quest> activeQuests;
  final String? lockedQuestId;
  final String? spinningHighlightId;
  final bool isSpinning;
  final int critRollsUsed;
  final int maxCritRolls;
  final VoidCallback onSpinRoulette;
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
    required this.isRageActive,
    required this.isWisdomActive,
    required this.activeQuests,
    required this.lockedQuestId,
    required this.spinningHighlightId,
    required this.isSpinning,
    required this.critRollsUsed,
    this.maxCritRolls = 2,
    required this.onSpinRoulette,
    required this.onCompleteQuest,
    required this.onDeleteQuest,
    required this.calculateDamage,
    this.isAppsLocked = false,
    this.blockedAppsCount = 0,
    this.onOpenAppBlocker,
  });

  @override
  Widget build(BuildContext context) {
    final lockedQuest = activeQuests.cast<Quest?>().firstWhere(
      (q) => q?.id == lockedQuestId,
      orElse: () => null,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          BossCard(
            boss: boss,
            bossLevel: bossLevel,
            bossCurrentHp: bossCurrentHp,
            bossMaxHp: bossMaxHp,
            goldReward: currentBossGoldReward,
            weaponLevel: weaponLevel,
            bonusWeaponDamage: bonusWeaponDamage,
            isRageActive: isRageActive,
            isWisdomActive: isWisdomActive,
          ),
          const SizedBox(height: 10),
          RouletteBanner(
            lockedQuest: lockedQuest,
            isSpinning: isSpinning,
            critRollsUsed: critRollsUsed,
            maxCritRolls: maxCritRolls,
            onSpin: onSpinRoulette,
          ),
          if (isAppsLocked) ...[
            const SizedBox(height: 10),
            InkWell(
              onTap: onOpenAppBlocker,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE63946).withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFE63946).withValues(alpha: 0.6),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.lock,
                      color: Color(0xFFE63946),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        blockedAppsCount > 0
                            ? '$blockedAppsCount aplikasi sandera terkunci! Selesaikan 1 quest untuk membuka.'
                            : 'Aplikasi sandera terkunci! Selesaikan 1 quest untuk membuka.',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right,
                      color: Colors.white60,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'QUEST AKTIF',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                  color: Colors.white70,
                ),
              ),
              Text(
                '${activeQuests.length} Tersisa',
                style: const TextStyle(fontSize: 12, color: Colors.white54),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: activeQuests.isEmpty
                ? const Center(
                    child: Text(
                      'Tidak ada quest aktif.\nCek tab History atau tekan + Quest Baru.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white54),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 80),
                    itemCount: activeQuests.length,
                    itemBuilder: (context, index) {
                      final quest = activeQuests[index];
                      final isLockedTarget = quest.id == lockedQuestId;
                      final isHighlighted = quest.id == spinningHighlightId;
                      final calculatedDmg = calculateDamage(quest);
                      final remaining = quest.deadline.difference(
                        DateTime.now(),
                      );
                      final isOverdue = quest.isFailed || remaining.isNegative;
                      final isUrgent = isOverdue || remaining.inMinutes < 10;

                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: isHighlighted
                              ? const Color(0xFFFFB703).withValues(alpha: 0.25)
                              : const Color(0xFF1C202B),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isLockedTarget || isHighlighted
                                ? const Color(0xFFFFB703)
                                : (isUrgent
                                      ? Colors.redAccent.withValues(alpha: 0.6)
                                      : Colors.transparent),
                            width: 1.8,
                          ),
                        ),
                        child: ListTile(
                          leading: IconButton(
                            icon: Icon(
                              Icons.radio_button_unchecked,
                              color: isLockedTarget
                                  ? const Color(0xFFFFB703)
                                  : Colors.white54,
                            ),
                            onPressed: () => onCompleteQuest(quest),
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  quest.title,
                                  style: TextStyle(
                                    fontWeight: isLockedTarget
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                              if (isOverdue)
                                Container(
                                  margin: const EdgeInsets.only(left: 6),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.redAccent.withValues(
                                      alpha: 0.2,
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: Colors.redAccent.withValues(
                                        alpha: 0.6,
                                      ),
                                    ),
                                  ),
                                  child: const Text(
                                    'TERLAMBAT',
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.redAccent,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Icon(
                                    quest.difficulty.icon,
                                    size: 13,
                                    color: quest.difficulty.color,
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      '${quest.difficulty.label} • $calculatedDmg DMG',
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: isLockedTarget
                                            ? const Color(0xFFFFB703)
                                            : quest.difficulty.color,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  Icon(
                                    Icons.timer_outlined,
                                    size: 13,
                                    color: isUrgent
                                        ? Colors.redAccent
                                        : Colors.white54,
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      isOverdue
                                          ? 'Waktu habis! Selesaikan untuk lanjut'
                                          : 'Tenggat: ${formatRemainingTime(quest.deadline)} (Penalti: Reset HP Boss)',
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: isUrgent
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                        color: isUrgent
                                            ? Colors.redAccent
                                            : Colors.white54,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          isThreeLine: true,
                          trailing: IconButton(
                            icon: Icon(
                              isOverdue
                                  ? Icons.lock_outline
                                  : Icons.delete_outline,
                              size: 20,
                              color: isOverdue
                                  ? Colors.redAccent.withValues(alpha: 0.45)
                                  : Colors.white38,
                            ),
                            tooltip: isOverdue
                                ? 'Quest terlambat tidak bisa dihapus'
                                : 'Hapus quest',
                            onPressed: isOverdue
                                ? null
                                : () => onDeleteQuest(quest),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
