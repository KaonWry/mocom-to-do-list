import 'package:flutter/material.dart';

import '../models/quest.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';

Future<void> showPunishmentDialog(
  BuildContext context, {
  required List<Quest> expiredQuests,
  required String bossName,
  required int bossMaxHp,
  bool appsLocked = false,
  int blockedAppsCount = 0,
}) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      title: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.errorContainer,
              borderRadius: BorderRadius.circular(AppRadius.base),
            ),
            child: const Icon(
              AppIcons.warning,
              color: AppColors.error,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            'PUNISHMENT!',
            style: AppTextStyles.headlineMd.copyWith(color: AppColors.error),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${expiredQuests.length} quest telah melewati tenggat waktu! $bossName memulihkan kekuatannya saat kamu lengah:',
            style: AppTextStyles.bodyMd.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          ...expiredQuests.map(
            (q) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                '• ${q.title}',
                style: AppTextStyles.labelLg,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.errorContainer,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: AppColors.error.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  AppIcons.favorite,
                  color: AppColors.error,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'HP $bossName kembali penuh ($bossMaxHp/$bossMaxHp HP)!',
                    style: AppTextStyles.labelSm.copyWith(
                      color: AppColors.onErrorContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (appsLocked && blockedAppsCount > 0) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.tertiaryContainer,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: AppColors.tertiary.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    AppIcons.lock,
                    color: AppColors.tertiary,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '$blockedAppsCount aplikasi sandera telah dikunci! Selesaikan 1 quest aktif untuk membukanya.',
                      style: AppTextStyles.labelSm.copyWith(
                        color: AppColors.onTertiaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.error,
            foregroundColor: AppColors.onError,
          ),
          child: const Text('Terima Hukuman'),
        ),
      ],
    ),
  );
}
