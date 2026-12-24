import 'package:flutter/material.dart';

import '../models/quest.dart';
import '../theme/animations.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// Achievements / quest history in the ChronoQuest pastel style.
class HistoryTab extends StatelessWidget {
  final List<Quest> historyQuests;
  final int totalDamageDealt;
  final VoidCallback onClearHistory;

  const HistoryTab({
    super.key,
    required this.historyQuests,
    required this.totalDamageDealt,
    required this.onClearHistory,
  });

  @override
  Widget build(BuildContext context) {
    final completedCount = historyQuests.where((q) => q.isDone).length;
    final failedCount = historyQuests.where((q) => q.isFailed).length;

    return Scaffold(
      backgroundColor: AppColors.questBoard,
      appBar: AppBar(
        title: Text('Achievements', style: AppTextStyles.headlineMd),
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(AppIcons.arrowBack, size: 20),
          onPressed: () => Navigator.maybePop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                boxShadow: AppColors.elevatedShadow,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _statColumn(
                      icon: AppIcons.taskAlt,
                      color: AppColors.secondary,
                      tint: AppColors.sageMint,
                      value: '$completedCount',
                      label: 'Selesai',
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 40,
                    color: AppColors.dividerCream,
                  ),
                  Expanded(
                    child: _statColumn(
                      icon: AppIcons.warning,
                      color: AppColors.error,
                      tint: AppColors.hardTint,
                      value: '$failedCount',
                      label: 'Terlambat',
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 40,
                    color: AppColors.dividerCream,
                  ),
                  Expanded(
                    child: _statColumn(
                      icon: AppIcons.bolt,
                      color: AppColors.tertiary,
                      tint: AppColors.butterYellow,
                      value: formatNumber(totalDamageDealt),
                      label: 'Total DMG',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'RIWAYAT QUEST',
                  style: AppTextStyles.labelXs.copyWith(
                    color: AppColors.onSurfaceVariant,
                    letterSpacing: 1,
                  ),
                ),
                if (historyQuests.isNotEmpty)
                  Pressable(
                    onTap: onClearHistory,
                    child: Container(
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
                            AppIcons.delete,
                            size: 14,
                            color: AppColors.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Bersihkan',
                            style: AppTextStyles.labelXs.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: historyQuests.isEmpty
                  ? Center(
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
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md,
                                ),
                              ),
                              child: const Icon(
                                AppIcons.emojiEvents,
                                color: AppColors.primary,
                                size: 28,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Belum ada riwayat quest.',
                            style: AppTextStyles.titleMd,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Selesaikan quest di tab Arena untuk mencatat sejarah!',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.labelSm.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 24),
                      itemCount: historyQuests.length,
                      itemBuilder: (context, index) {
                        final quest = historyQuests[index];
                        final wasOverdue = quest.isFailed;
                        return FadeSlideIn(
                          key: ValueKey('history-${quest.id}'),
                          delay: Duration(milliseconds: index * 35),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              boxShadow: AppColors.cardShadow,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: wasOverdue
                                        ? AppColors.hardTint
                                        : AppColors.sageMint,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.base,
                                    ),
                                  ),
                                  child: Icon(
                                    wasOverdue
                                        ? AppIcons.warning
                                        : AppIcons.check,
                                    size: 20,
                                    color: wasOverdue
                                        ? AppColors.error
                                        : AppColors.secondary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        quest.title,
                                        style: AppTextStyles.titleMd.copyWith(
                                          decoration: TextDecoration.lineThrough,
                                          color: AppColors.onSurfaceVariant,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: quest
                                                  .difficulty
                                                  .chipColor,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                    AppRadius.pill,
                                                  ),
                                            ),
                                            child: Text(
                                              '${quest.difficulty.label} • -${quest.damageDealt ?? quest.difficulty.damage} DMG${wasOverdue ? ' (Terlambat)' : ''}',
                                              style: AppTextStyles.labelXs,
                                            ),
                                          ),
                                          Text(
                                            'Selesai: ${formatDateTime(quest.finishedAt)}',
                                            style: AppTextStyles.labelXs
                                                .copyWith(
                                                  color: wasOverdue
                                                      ? AppColors.coralHeart
                                                      : AppColors
                                                            .onSurfaceVariant,
                                                  fontFeatures:
                                                      kTabularFigures,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statColumn({
    required IconData icon,
    required Color color,
    required Color tint,
    required String value,
    required String label,
  }) {
    return Column(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: tint,
            borderRadius: BorderRadius.circular(AppRadius.base),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: AppTextStyles.headlineMd.copyWith(
            fontFeatures: kTabularFigures,
          ),
        ),
        Text(
          label,
          style: AppTextStyles.labelXs.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
