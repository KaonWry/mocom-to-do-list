import 'package:flutter/material.dart';
import '../models/quest.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';

Future<bool?> showConfirmQuestDialog(
  BuildContext context, {
  required Quest quest,
  required String bossName,
  required int previewDamage,
  required int previewXp,
  required bool isCritical,
  required int bonusWeaponDamage,
  required int weaponLevel,
  required bool isRageActive,
  required bool isWisdomActive,
  bool isWeakness = false,
}) {
  return showDialog<bool>(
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
              color: AppColors.butterYellow,
              borderRadius: BorderRadius.circular(AppRadius.base),
            ),
            child: const Icon(
              AppIcons.swords,
              color: AppColors.onSurface,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text('Konfirmasi Quest', style: AppTextStyles.headlineMd),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Apakah kamu yakin sudah menyelesaikan tugas ini sebelum tenggat waktu?',
            style: AppTextStyles.bodyMd.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.questBoard,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.dividerCream),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(quest.title, style: AppTextStyles.titleMd),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      AppIcons.swords,
                      size: 15,
                      color: AppColors.coralHeart,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Total Serangan: -$previewDamage HP ke $bossName',
                        style: AppTextStyles.labelSm.copyWith(
                          color: AppColors.coralHeart,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      AppIcons.star,
                      size: 15,
                      color: AppColors.coinGold,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Hadiah EXP: +$previewXp XP',
                        style: AppTextStyles.labelSm.copyWith(
                          color: AppColors.tertiary,
                        ),
                      ),
                    ),
                  ],
                ),
                if (isCritical ||
                    isWeakness ||
                    bonusWeaponDamage > 0 ||
                    isRageActive ||
                    isWisdomActive) ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Divider(),
                  ),
                  Text(
                    'Bonus Aktif:',
                    style: AppTextStyles.labelXs.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  if (bonusWeaponDamage > 0)
                    Text(
                      '  + Senjata Lv.$weaponLevel (+$bonusWeaponDamage Base DMG)',
                      style: AppTextStyles.labelXs.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  if (isCritical)
                    Text(
                      '  + Target Roulette (1.5x CRIT)',
                      style: AppTextStyles.labelXs.copyWith(
                        color: AppColors.tertiary,
                      ),
                    ),
                  if (isWeakness)
                    Text(
                      '  + Weakness Hit (2x DMG)',
                      style: AppTextStyles.labelXs.copyWith(
                        color: AppColors.secondary,
                      ),
                    ),
                  if (isRageActive)
                    Text(
                      '  + Rage Potion (2x DMG)',
                      style: AppTextStyles.labelXs.copyWith(
                        color: AppColors.coralHeart,
                      ),
                    ),
                  if (isWisdomActive)
                    Text(
                      '  + Wisdom Elixir (2x EXP)',
                      style: AppTextStyles.labelXs.copyWith(
                        color: AppColors.mysticPurple,
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.pop(context, true),
          icon: const Icon(AppIcons.bolt, size: 17),
          label: const Text('Serang!'),
        ),
      ],
    ),
  );
}
