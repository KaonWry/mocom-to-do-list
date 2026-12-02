import 'package:flutter/material.dart';

import '../services/ai_service.dart';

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
      backgroundColor: const Color(0xFF1C202B),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0x88FFB703), width: 1.5),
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
                  color: const Color(0xFFFFB703).withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(
                    color: const Color(0xFFFFB703).withValues(alpha: 0.5),
                  ),
                ),
                child: const Text(
                  'UJIAN SPHINX PENJAGA GERBANG',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                    color: Color(0xFFFFB703),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '${widget.blockedAppLabel} Terkunci!',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 14),
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: CircularProgressIndicator(color: Color(0xFFFFB703)),
                )
              else ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF11131A),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '"${data?['riddle_intro'] ?? ''}"',
                        style: const TextStyle(
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                          color: Color(0xFF9D7BFF),
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        data?['question']?.toString() ?? '',
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ...List.generate(options.length, (idx) {
                  final label = String.fromCharCode(65 + idx);
                  Color borderColor = Colors.white12;
                  Color bgColor = const Color(0xFF11131A);
                  Color textColor = Colors.white;

                  if (hasAnswered) {
                    if (idx == correctIndex) {
                      borderColor = const Color(0xFF22C55E);
                      bgColor = const Color(0xFF22C55E).withValues(alpha: 0.18);
                      textColor = const Color(0xFF86EFAC);
                    } else if (idx == _selectedIndex) {
                      borderColor = const Color(0xFFE63946);
                      bgColor = const Color(0xFFE63946).withValues(alpha: 0.18);
                      textColor = const Color(0xFFFCA5A5);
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
                      borderRadius: BorderRadius.circular(12),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: bgColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: borderColor, width: 1.4),
                        ),
                        child: Text(
                          '$label. ${options[idx]}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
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
                      color: (isCorrect
                              ? const Color(0xFF22C55E)
                              : const Color(0xFFE63946))
                          .withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: (isCorrect
                                ? const Color(0xFF22C55E)
                                : const Color(0xFFE63946))
                            .withValues(alpha: 0.5),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isCorrect
                              ? 'Jawaban Benar! Gerbang terbuka sementara (2 menit).'
                              : 'Jawaban Salah! Gerbang tetap terkunci.',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            color: isCorrect
                                ? const Color(0xFF4ADE80)
                                : const Color(0xFFF87171),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          data?['explanation']?.toString() ?? '',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white70,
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
                      icon: const Icon(Icons.refresh_rounded, size: 16),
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
                            ? const Color(0xFF22C55E)
                            : const Color(0xFFFFB703),
                        foregroundColor: Colors.black,
                      ),
                      child: Text(
                        isCorrect ? 'Masuk Sementara' : 'Tutup',
                        style: const TextStyle(fontWeight: FontWeight.bold),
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
