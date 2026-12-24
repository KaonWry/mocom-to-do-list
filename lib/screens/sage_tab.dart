import 'dart:async';

import 'package:flutter/material.dart';

import '../models/boss_profile.dart';
import '../models/quest.dart';
import '../theme/animations.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';

/// ChronoQuest — Sage AI Advisor & Guide.
/// 1:1 recreation of the "sage_ai_advisor_guide" reference screen.
class SageTab extends StatefulWidget {
  final BossProfile boss;
  final int bossLevel;
  final List<Quest> activeQuests;
  final bool weaknessRule;
  final String reply;
  final int replyVersion;
  final bool isSending;
  final bool hasChatHistory;
  final ValueChanged<String> onSend;
  final VoidCallback onToggleWeakness;
  final ValueChanged<String> onSortQuests;
  final VoidCallback onAskFaq;
  final VoidCallback onOpenChatHistory;
  final VoidCallback onBack;

  const SageTab({
    super.key,
    required this.boss,
    required this.bossLevel,
    required this.activeQuests,
    required this.weaknessRule,
    required this.reply,
    required this.replyVersion,
    required this.isSending,
    required this.hasChatHistory,
    required this.onSend,
    required this.onToggleWeakness,
    required this.onSortQuests,
    required this.onAskFaq,
    required this.onOpenChatHistory,
    required this.onBack,
  });

  @override
  State<SageTab> createState() => _SageTabState();
}

class _SageTabState extends State<SageTab> {
  final TextEditingController _inputController = TextEditingController();
  final FocusNode _inputFocus = FocusNode();
  int _selectedMode = 0;
  String _applyLabel = 'Apply Smart Quest Order';
  Timer? _applyTimer;

  @override
  void dispose() {
    _applyTimer?.cancel();
    _inputController.dispose();
    _inputFocus.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _inputController.text.trim();
    if (text.isEmpty || widget.isSending) return;
    _inputController.clear();
    widget.onSend(text);
  }

  void _applySmartOrder() {
    widget.onSortQuests('smart');
    _applyTimer?.cancel();
    setState(() => _applyLabel = 'Smart Quest Order Applied!');
    _applyTimer = Timer(const Duration(milliseconds: 2200), () {
      if (mounted) setState(() => _applyLabel = 'Apply Smart Quest Order');
    });
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final easyCount = widget.activeQuests
        .where((q) => q.difficulty == QuestDifficulty.easy)
        .length;
    final dueSoon = widget.activeQuests
        .where(
          (q) =>
              q.deadline.difference(now) < const Duration(hours: 3) &&
              !q.deadline.isBefore(now),
        )
        .length;
    final weakness = widget.boss.weakness;

    return ColoredBox(
      color: AppColors.questBoard,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 448),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 44,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          children: [
                            _buildHeader(),
                            const SizedBox(height: 16),
                            _buildMascotGrid(
                              easyCount: easyCount,
                              dueSoon: dueSoon,
                              weakness: weakness,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildFooter(),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    const accentColors = [
      AppColors.skyBlue,
      AppColors.sageTeal,
      AppColors.butterYellow,
    ];
    const modeNames = [
      'Tactical Owl Mode',
      'Speed Owl Mode',
      'Lore Owl Mode',
    ];

    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _RoundBackButton(onTap: widget.onBack),
            Expanded(
              child: Column(
                children: [
                  const SizedBox(height: 4),
                  Text(
                    'Based on your quests, Sage recommends',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.labelSm.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Sage’s Wisdom',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.headlineLg,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 40),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (index) {
            final selected = _selectedMode == index;
            return Padding(
              padding: EdgeInsets.only(left: index == 0 ? 0 : 16),
              child: Tooltip(
                message: modeNames[index],
                child: Semantics(
                  button: true,
                  selected: selected,
                  label: modeNames[index],
                  child: Pressable(
                    onTap: () => setState(() => _selectedMode = index),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedContainer(
                          duration: !motionEnabled(context)
                              ? Duration.zero
                              : AppDurations.micro,
                          curve: AppCurves.easeOut,
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(
                              color: selected
                                  ? accentColors[index]
                                  : accentColors[index].withValues(alpha: 0.45),
                              width: 2,
                            ),
                            boxShadow: AppColors.cardShadow,
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Image.asset(
                            'assets/images/mascot_owl.png',
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 4),
                        AnimatedContainer(
                          duration: AppDurations.micro,
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.primary
                                : AppColors.dividerCream,
                            shape: BoxShape.circle,
                            boxShadow: selected ? AppColors.cardShadow : null,
                          ),
                          child: Icon(
                            AppIcons.check,
                            size: 12,
                            color: selected
                                ? AppColors.onPrimary
                                : AppColors.mutedGray,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildMascotGrid({
    required int easyCount,
    required int dueSoon,
    required QuestDifficulty weakness,
  }) {
    final cards = [
      _SageCardData(
        background: AppColors.skyTint,
        asset: 'assets/images/mascot_hourglass.png',
        title: 'Quick Wins',
        subtitle: '$easyCount easy tasks • 15m',
        buttonLabel: 'Sort First',
        primaryButton: false,
        floatPeriod: const Duration(milliseconds: 3200),
        onTap: () => widget.onSortQuests('quick'),
      ),
      _SageCardData(
        background: AppColors.sageMint,
        asset: 'assets/images/mascot_flame.png',
        title: 'Urgent Boss',
        subtitle: '$dueSoon due soon • 2x DMG',
        buttonLabel: 'Prioritize',
        primaryButton: false,
        floatPeriod: const Duration(milliseconds: 3600),
        onTap: () => widget.onSortQuests('urgent'),
      ),
      _SageCardData(
        background: AppColors.butterYellow,
        asset: 'assets/images/mascot_orb.png',
        title: 'Weakness Hit',
        subtitle: 'Match ${weakness.label} rule',
        buttonLabel: widget.weaknessRule ? 'Applied' : 'Apply',
        primaryButton: widget.weaknessRule,
        floatPeriod: const Duration(milliseconds: 2800),
        onTap: widget.onToggleWeakness,
      ),
      _SageCardData(
        background: AppColors.hardTint,
        asset: 'assets/images/mascot_scroll.png',
        title: 'Sage Guide',
        subtitle: 'App rules & FAQ',
        buttonLabel: 'Ask FAQ',
        primaryButton: false,
        floatPeriod: const Duration(milliseconds: 4000),
        onTap: widget.onAskFaq,
      ),
    ];

    // Plain rows instead of a shrink-wrapped GridView: the grid sits inside a
    // min-height Column, and a viewport cannot report intrinsic dimensions.
    final gridWidth = (MediaQuery.sizeOf(context).width - 32).clamp(0, 448);
    final cardHeight = ((gridWidth - 12) / 2 / 0.9).clamp(170.0, 220.0);

    Widget cardAt(int index) {
      return Expanded(
        child: SizedBox(
          height: cardHeight,
          child: FadeSlideIn(
            delay: Duration(milliseconds: 50 * index),
            child: _SageCard(data: cards[index], index: index),
          ),
        ),
      );
    }

    return Column(
      children: [
        Row(children: [cardAt(0), const SizedBox(width: 12), cardAt(1)]),
        const SizedBox(height: 12),
        Row(children: [cardAt(2), const SizedBox(width: 12), cardAt(3)]),
      ],
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        GestureDetector(
          onTap: widget.hasChatHistory ? widget.onOpenChatHistory : null,
          behavior: HitTestBehavior.opaque,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
              boxShadow: AppColors.elevatedShadow,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(
                    AppIcons.autoAwesome,
                    size: 16,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: widget.isSending
                      ? Row(
                          children: [
                            Text(
                              'Sage is reading the arena...',
                              style: AppTextStyles.bodyMd.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const _TypingDots(),
                          ],
                        )
                      : _TypewriterText(
                          key: ValueKey('reply-${widget.replyVersion}'),
                          text: widget.reply,
                          style: AppTextStyles.bodyMd,
                        ),
                ),
                if (widget.hasChatHistory) ...[
                  const SizedBox(width: 6),
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      AppIcons.chevronRight,
                      size: 16,
                      color: AppColors.mutedGray,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.only(left: 16, right: 4, top: 4, bottom: 4),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(
              color: AppColors.outlineVariant.withValues(alpha: 0.4),
            ),
            boxShadow: AppColors.cardShadow,
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _inputController,
                  focusNode: _inputFocus,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _submit(),
                  style: AppTextStyles.bodyMd,
                  decoration: const InputDecoration(
                    hintText: 'Ask Sage about your quests...',
                    filled: false,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Pressable(
                onTap: widget.isSending ? null : _submit,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: widget.isSending
                      ? const Padding(
                          padding: EdgeInsets.all(10),
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(
                          AppIcons.send,
                          size: 16,
                          color: AppColors.onPrimary,
                        ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Pressable(
          onTap: _applySmartOrder,
          pressedScale: 0.98,
          child: AnimatedContainer(
            duration: AppDurations.micro,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            decoration: BoxDecoration(
              color: _applyLabel.endsWith('!')
                  ? AppColors.secondary
                  : AppColors.primary,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.22),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Text(
              _applyLabel,
              textAlign: TextAlign.center,
              style: AppTextStyles.labelLg.copyWith(color: AppColors.onPrimary),
            ),
          ),
        ),
      ],
    );
  }
}

class _SageCardData {
  final Color background;
  final String asset;
  final String title;
  final String subtitle;
  final String buttonLabel;
  final bool primaryButton;
  final Duration floatPeriod;
  final VoidCallback onTap;

  const _SageCardData({
    required this.background,
    required this.asset,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.primaryButton,
    required this.floatPeriod,
    required this.onTap,
  });
}

class _SageCard extends StatelessWidget {
  final _SageCardData data;
  final int index;

  const _SageCard({required this.data, required this.index});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: data.background,
        borderRadius: BorderRadius.circular(AppRadius.md),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Floaty(
            enabled: motionEnabled(context),
            amplitude: 3,
            period: data.floatPeriod,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.md),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.slateText.withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(data.asset, fit: BoxFit.cover),
            ),
          ),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  data.title,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMd,
                ),
                const SizedBox(height: 2),
                Text(
                  data.subtitle,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelXs.copyWith(
                    color: AppColors.onSurfaceVariant,
                    fontFeatures: kTabularFigures,
                  ),
                ),
              ],
            ),
          ),
          Pressable(
            onTap: data.onTap,
            child: AnimatedContainer(
              duration: AppDurations.micro,
              curve: AppCurves.easeOut,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: data.primaryButton
                    ? AppColors.primary
                    : AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                boxShadow: data.primaryButton
                    ? null
                    : AppColors.cardShadow,
              ),
              child: Text(
                data.buttonLabel,
                textAlign: TextAlign.center,
                style: AppTextStyles.labelSm.copyWith(
                  color: data.primaryButton
                      ? AppColors.onPrimary
                      : AppColors.onSurface,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundBackButton extends StatelessWidget {
  final VoidCallback onTap;

  const _RoundBackButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Back to Battle',
      child: Semantics(
        button: true,
        label: 'Back to Battle',
        child: Pressable(
          onTap: onTap,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              boxShadow: AppColors.cardShadow,
            ),
            child: const Icon(
              AppIcons.arrowBack,
              size: 18,
              color: AppColors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

/// Typewriter reveal for Sage's reply (18ms per character).
class _TypewriterText extends StatefulWidget {
  final String text;
  final TextStyle style;

  const _TypewriterText({super.key, required this.text, required this.style});

  @override
  State<_TypewriterText> createState() => _TypewriterTextState();
}

class _TypewriterTextState extends State<_TypewriterText> {
  Timer? _timer;
  int _visibleChars = 0;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _start();
  }

  void _start() {
    _timer?.cancel();
    if (reduceMotion(context)) {
      _visibleChars = widget.text.length;
      return;
    }
    _visibleChars = 0;
    _timer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _visibleChars = (_visibleChars + 2).clamp(0, widget.text.length);
      });
      if (_visibleChars >= widget.text.length) timer.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shown = widget.text.substring(
      0,
      _visibleChars.clamp(0, widget.text.length),
    );
    return Text(shown, style: widget.style);
  }
}

class _TypingDots extends StatefulWidget {
  const _TypingDots();

  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (index) {
            final phase = (_controller.value - (index * 0.2)) % 1.0;
            final opacity = phase < 0.5
                ? 0.35 + (phase * 1.3)
                : 1.0 - ((phase - 0.5) * 1.3);
            return Container(
              width: 6,
              height: 6,
              margin: EdgeInsets.only(right: index < 2 ? 4 : 0),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(
                  alpha: opacity.clamp(0.25, 1.0),
                ),
                shape: BoxShape.circle,
              ),
            );
          }),
        );
      },
    );
  }
}
