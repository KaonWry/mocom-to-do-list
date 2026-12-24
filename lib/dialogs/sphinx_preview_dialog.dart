import 'package:flutter/material.dart';

import '../services/ai_service.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';

Future<void> showSphinxChallengeDialog(
  BuildContext context, {
  String blockedAppLabel = 'Aplikasi Sandera (Demo)',
  VoidCallback? onUnlockSuccess,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (context) => SphinxChallengeDialog(
      blockedAppLabel: blockedAppLabel,
      onUnlockSuccess: onUnlockSuccess,
    ),
  );
}

class SphinxChallengeDialog extends StatefulWidget {
  final String blockedAppLabel;
  final VoidCallback? onUnlockSuccess;

  const SphinxChallengeDialog({
    super.key,
    required this.blockedAppLabel,
    this.onUnlockSuccess,
  });

  @override
  State<SphinxChallengeDialog> createState() => _SphinxChallengeDialogState();
}

class _SphinxChallengeDialogState extends State<SphinxChallengeDialog> {
  Map<String, dynamic>? _questionData;
  bool _isLoading = true;
  int? _selectedIndex;

  @override
  void initState() {
    super.initState();
    _loadQuestion();
  }

  Future<void> _loadQuestion() async {
    final cached = await AiService.getCachedSphinxQuestion();
    final data = cached ?? await AiService.prefetchSphinxQuestion();
    if (!mounted) return;
    setState(() {
      _questionData = data;
      _isLoading = false;
    });
  }

  Future<void> _refreshNextQuestion() async {
    setState(() {
      _isLoading = true;
      _selectedIndex = null;
    });
    final fresh = await AiService.prefetchSphinxQuestion();
    if (!mounted) return;
    setState(() {
      _questionData = fresh;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = _questionData;
    final int correctIndex = (data?['correct_index'] as int?) ?? 0;
    final List<String> options = (data?['options'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();
    final bool hasAnswered = _selectedIndex != null;
    final bool isCorrect = hasAnswered && _selectedIndex == correctIndex;

    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(
          color: AppColors.mysticPurple.withValues(alpha: 0.4),
          width: 1.5,
        ),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.mysticPurple.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  'UJIAN SPHINX PENJAGA GERBANG',
                  style: AppTextStyles.labelXs.copyWith(
                    fontSize: 10,
                    letterSpacing: 0.8,
                    color: AppColors.mysticPurple,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '${widget.blockedAppLabel} Terkunci!',
                textAlign: TextAlign.center,
                style: AppTextStyles.headlineMd,
              ),
              const SizedBox(height: 14),
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: CircularProgressIndicator(color: AppColors.primary),
                )
              else ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.questBoard,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.dividerCream),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '"${data?['riddle_intro'] ?? ''}"',
                        style: AppTextStyles.labelSm.copyWith(
                          fontStyle: FontStyle.italic,
                          color: AppColors.mysticPurple,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        data?['question']?.toString() ?? '',
                        style: AppTextStyles.bodyMd.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ...List.generate(options.length, (idx) {
                  final label = String.fromCharCode(65 + idx);
                  Color borderColor = Colors.transparent;
                  Color bgColor = AppColors.surfaceContainer;
                  Color textColor = AppColors.onSurface;

                  if (hasAnswered) {
                    if (idx == correctIndex) {
                      borderColor = AppColors.secondary;
                      bgColor = AppColors.sageMint;
                      textColor = AppColors.onSecondaryContainer;
                    } else if (idx == _selectedIndex) {
                      borderColor = AppColors.error;
                      bgColor = AppColors.errorContainer;
                      textColor = AppColors.onErrorContainer;
                    }
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      onTap: hasAnswered
                          ? null
                          : () {
                              setState(() {
                                _selectedIndex = idx;
                              });
                              AiService.prefetchSphinxQuestion();
                            },
                      borderRadius: BorderRadius.circular(AppRadius.base),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        curve: AppCurves.easeOut,
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: bgColor,
                          borderRadius: BorderRadius.circular(AppRadius.base),
                          border: Border.all(color: borderColor, width: 1.4),
                        ),
                        child: Text(
                          '$label. ${options[idx]}',
                          style: AppTextStyles.bodyMd.copyWith(color: textColor),
                        ),
                      ),
                    ),
                  );
                }),
                if (hasAnswered) ...[
                  const SizedBox(height: 4),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isCorrect
                          ? AppColors.sageMint
                          : AppColors.errorContainer,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(
                        color: isCorrect
                            ? AppColors.secondary
                            : AppColors.error,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isCorrect
                              ? 'Jawaban Benar! Gerbang terbuka sementara (2 menit).'
                              : 'Jawaban Salah! Gerbang tetap terkunci.',
                          style: AppTextStyles.labelSm.copyWith(
                            color: isCorrect
                                ? AppColors.onSecondaryContainer
                                : AppColors.onErrorContainer,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          data?['explanation']?.toString() ?? '',
                          style: AppTextStyles.labelXs.copyWith(
                            color: AppColors.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: _refreshNextQuestion,
                      icon: const Icon(AppIcons.refresh, size: 15),
                      label: const Text('Soal Baru'),
                    ),
                    const Spacer(),
                    FilledButton(
                      onPressed: () {
                        if (isCorrect) {
                          widget.onUnlockSuccess?.call();
                        }
                        Navigator.pop(context);
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: isCorrect
                            ? AppColors.secondary
                            : AppColors.primary,
                      ),
                      child: Text(
                        isCorrect ? 'Masuk Sementara' : 'Tutup',
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
