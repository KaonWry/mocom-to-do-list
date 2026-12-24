import 'package:flutter/material.dart';

import '../services/ai_service.dart';
import '../theme/animations.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';

Future<void> showSageChatSheet(
  BuildContext context, {
  String avatarAsset = 'assets/images/mascot_owl.png',
  required List<Map<String, String>> chatHistory,
  required String Function() gameStateContextBuilder,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => SageChatSheet(
      avatarAsset: avatarAsset,
      chatHistory: chatHistory,
      gameStateContextBuilder: gameStateContextBuilder,
    ),
  );
}

class SageChatSheet extends StatefulWidget {
  final String avatarAsset;
  final List<Map<String, String>> chatHistory;
  final String Function() gameStateContextBuilder;

  const SageChatSheet({
    super.key,
    this.avatarAsset = 'assets/images/mascot_owl.png',
    required this.chatHistory,
    required this.gameStateContextBuilder,
  });

  @override
  State<SageChatSheet> createState() => _SageChatSheetState();
}

class _SageChatSheetState extends State<SageChatSheet>
    with SingleTickerProviderStateMixin {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final AnimationController _pulseController;
  bool _isSending = false;

  static const List<String> _quickPrompts = [
    'Quest mana yang harus kukerjakan sekarang?',
    'Strategi cepat kalahkan Boss saat ini',
    'Atur prioritas berdasarkan tenggat waktu',
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    if (!kTestEnvironment) _pulseController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 280),
        curve: AppCurves.easeOut,
      );
    });
  }

  Future<void> _sendMessage([String? presetText]) async {
    final text = (presetText ?? _inputController.text).trim();
    if (text.isEmpty || _isSending) return;

    if (presetText == null) {
      _inputController.clear();
    }

    setState(() {
      widget.chatHistory.add({'role': 'user', 'text': text});
      _isSending = true;
    });
    _scrollToBottom();

    final reply = await AiService.askSage(
      List<Map<String, String>>.from(widget.chatHistory),
      widget.gameStateContextBuilder(),
    );

    if (!mounted) return;
    setState(() {
      widget.chatHistory.add({'role': 'model', 'text': reply});
      _isSending = false;
    });
    _scrollToBottom();
  }

  void _clearChat() {
    if (_isSending) return;
    setState(() {
      widget.chatHistory.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final sheetHeight = MediaQuery.sizeOf(context).height * 0.78;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        height: sheetHeight,
        decoration: const BoxDecoration(
          color: AppColors.questBoard,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.outlineVariant,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
            ),
            _buildHeader(),
            const Divider(height: 1),
            Expanded(
              child: widget.chatHistory.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                      itemCount:
                          widget.chatHistory.length + (_isSending ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (_isSending && index == widget.chatHistory.length) {
                          return const _SageTypingBubble();
                        }
                        final message = widget.chatHistory[index];
                        final isUser = message['role'] == 'user';
                        return _AnimatedChatBubble(
                          text: message['text'] ?? '',
                          isUser: isUser,
                        );
                      },
                    ),
            ),
            if (!_isSending) _buildQuickPromptStrip(),
            _buildInputBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      child: Row(
        children: [
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              final glow = reduceMotion(context) ? 0.0 : _pulseController.value;
              return Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.skyBlue, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(
                        alpha: 0.12 + (0.14 * glow),
                      ),
                      blurRadius: 12 + (6 * glow),
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: child,
              );
            },
            child: Image.asset(
              widget.avatarAsset,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Sage Penasihat', style: AppTextStyles.titleMd),
                const SizedBox(height: 2),
                Text(
                  'Ahli Strategi Quest • Siap Memandu',
                  style: AppTextStyles.labelXs.copyWith(
                    color: AppColors.secondary,
                  ),
                ),
              ],
            ),
          ),
          if (widget.chatHistory.isNotEmpty)
            IconButton(
              tooltip: 'Reset obrolan',
              onPressed: _clearChat,
              icon: const Icon(
                AppIcons.refresh,
                size: 18,
                color: AppColors.mutedGray,
              ),
            ),
          IconButton(
            tooltip: 'Tutup',
            onPressed: () => Navigator.pop(context),
            icon: const Icon(
              AppIcons.close,
              size: 20,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Floaty(
              enabled: motionEnabled(context),
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.skyBlue, width: 2),
                  boxShadow: AppColors.elevatedShadow,
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  widget.avatarAsset,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Menara Konsultasi Sage', style: AppTextStyles.titleMd),
            const SizedBox(height: 8),
            Text(
              'Tanyakan urutan quest terbaik berdasarkan tenggat waktu dan sisa HP Boss. Sage hanya membahas quest dan strategi produktivitasmu.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMd.copyWith(
                color: AppColors.onSurfaceVariant,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickPromptStrip() {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _quickPrompts.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final prompt = _quickPrompts[index];
          return ActionChip(
            backgroundColor: AppColors.surface,
            side: const BorderSide(color: AppColors.outlineVariant),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            label: Text(
              prompt,
              style: AppTextStyles.labelXs.copyWith(color: AppColors.onSurface),
            ),
            onPressed: () => _sendMessage(prompt),
          );
        },
      ),
    );
  }

  Widget _buildInputBar() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _inputController,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _sendMessage(),
                style: AppTextStyles.bodyMd,
                decoration: InputDecoration(
                  hintText: 'Tanya taktik ke Sage...',
                  filled: true,
                  fillColor: AppColors.surface,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.4,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Pressable(
              onTap: _isSending ? null : () => _sendMessage(),
              child: Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: _isSending
                    ? const Padding(
                        padding: EdgeInsets.all(14),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(
                        AppIcons.send,
                        size: 18,
                        color: AppColors.onPrimary,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedChatBubble extends StatelessWidget {
  final String text;
  final bool isUser;

  const _AnimatedChatBubble({required this.text, required this.isUser});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 240),
      curve: AppCurves.easeOut,
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 10 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Align(
        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.78,
          ),
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: isUser ? AppColors.primaryContainer : AppColors.surface,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(AppRadius.md),
              topRight: const Radius.circular(AppRadius.md),
              bottomLeft: Radius.circular(isUser ? AppRadius.md : 4),
              bottomRight: Radius.circular(isUser ? 4 : AppRadius.md),
            ),
            boxShadow: AppColors.cardShadow,
          ),
          child: Text(
            text,
            style: AppTextStyles.bodyMd.copyWith(
              color: isUser ? AppColors.onPrimaryContainer : AppColors.onSurface,
              height: 1.45,
            ),
          ),
        ),
      ),
    );
  }
}

class _SageTypingBubble extends StatefulWidget {
  const _SageTypingBubble();

  @override
  State<_SageTypingBubble> createState() => _SageTypingBubbleState();
}

class _SageTypingBubbleState extends State<_SageTypingBubble>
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
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          boxShadow: AppColors.cardShadow,
        ),
        child: AnimatedBuilder(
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
                  width: 7,
                  height: 7,
                  margin: EdgeInsets.only(right: index < 2 ? 5 : 0),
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
        ),
      ),
    );
  }
}
