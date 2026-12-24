import 'package:flutter/material.dart';

import '../models/quest.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

Future<Quest?> showAddQuestDialog(BuildContext context) {
  return showDialog<Quest>(
    context: context,
    builder: (context) => const AddQuestDialog(),
  );
}

class AddQuestDialog extends StatefulWidget {
  const AddQuestDialog({super.key});

  @override
  State<AddQuestDialog> createState() => _AddQuestDialogState();
}

class _AddQuestDialogState extends State<AddQuestDialog> {
  final TextEditingController _titleController = TextEditingController();
  QuestDifficulty _selectedDifficulty = QuestDifficulty.medium;
  DateTime _selectedDeadline = DateTime.now().add(const Duration(hours: 3));

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _showFeedback(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  Future<void> _pickCustomDateTime() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDeadline.isAfter(now) ? _selectedDeadline : now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDeadline),
    );
    if (pickedTime == null || !mounted) return;

    final combined = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    if (combined.isBefore(DateTime.now())) {
      _showFeedback('Tenggat waktu tidak boleh di masa lalu!');
      return;
    }

    setState(() {
      _selectedDeadline = combined;
    });
  }

  void _saveQuest() {
    final text = _titleController.text.trim();
    if (text.isEmpty) return;

    final quest = Quest(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: text,
      difficulty: _selectedDifficulty,
      deadline: _selectedDeadline,
    );
    Navigator.pop(context, quest);
  }

  Widget _deadlineChip(String label, VoidCallback onTap) {
    return ActionChip(
      backgroundColor: AppColors.surfaceContainer,
      side: BorderSide.none,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      label: Text(
        label,
        style: AppTextStyles.labelSm.copyWith(color: AppColors.onSurface),
      ),
      onPressed: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer,
                            borderRadius: BorderRadius.circular(AppRadius.base),
                          ),
                          child: const Icon(
                            AppIcons.addTask,
                            color: AppColors.onPrimaryContainer,
                            size: 19,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            'Tambah Quest Baru',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.headlineMd,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(AppIcons.close, size: 18),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    color: AppColors.mutedGray,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: _titleController,
                        autofocus: true,
                        style: AppTextStyles.bodyMd,
                        decoration: InputDecoration(
                          hintText: 'Contoh: Selesaikan bab 2 skripsi...',
                          filled: true,
                          fillColor: AppColors.surfaceContainer,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Tingkat Kesulitan (Damage vs Punishment):',
                        style: AppTextStyles.labelSm.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: QuestDifficulty.values.map((diff) {
                          final isSelected = _selectedDifficulty == diff;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: PressableChip(
                              selected: isSelected,
                              color: diff.color,
                              tint: diff.chipColor,
                              label:
                                  '${diff.label} (${diff.damage} DMG | Penalti: Reset HP Boss)',
                              onTap: () =>
                                  setState(() => _selectedDifficulty = diff),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Tenggat Waktu (Deadline):',
                        style: AppTextStyles.labelSm.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          _deadlineChip('+10 detik (DEBUG)', () {
                            setState(() {
                              _selectedDeadline = DateTime.now().add(
                                const Duration(seconds: 10),
                              );
                            });
                          }),
                          _deadlineChip('+1 Jam', () {
                            setState(() {
                              _selectedDeadline = DateTime.now().add(
                                const Duration(hours: 1),
                              );
                            });
                          }),
                          _deadlineChip('+3 Jam', () {
                            setState(() {
                              _selectedDeadline = DateTime.now().add(
                                const Duration(hours: 3),
                              );
                            });
                          }),
                          _deadlineChip('Besok', () {
                            setState(() {
                              _selectedDeadline = DateTime.now().add(
                                const Duration(days: 1),
                              );
                            });
                          }),
                        ],
                      ),
                      const SizedBox(height: 10),
                      InkWell(
                        onTap: _pickCustomDateTime,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.skyTint.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                AppIcons.eventAvailable,
                                color: AppColors.primary,
                                size: 18,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Batas: ${formatDateTime(_selectedDeadline)}',
                                  style: AppTextStyles.labelSm,
                                ),
                              ),
                              Text(
                                'Ubah',
                                style: AppTextStyles.labelSm.copyWith(
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: _saveQuest,
                      icon: const Icon(AppIcons.addTask, size: 18),
                      label: const Text('Simpan Quest'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PressableChip extends StatelessWidget {
  final bool selected;
  final Color color;
  final Color tint;
  final String label;
  final VoidCallback onTap;

  const PressableChip({
    super.key,
    required this.selected,
    required this.color,
    required this.tint,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: AppDurations.micro,
        curve: AppCurves.easeOut,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? tint : AppColors.surfaceContainer,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: selected ? color : Colors.transparent,
            width: 1.6,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              size: 16,
              color: selected ? color : AppColors.mutedGray,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.labelSm.copyWith(
                  color: selected ? AppColors.onSurface : AppColors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
