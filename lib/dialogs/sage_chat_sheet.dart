import 'package:flutter/material.dart';

import '../services/ai_service.dart';

Future<void> showSageChatSheet(
  BuildContext context, {
  required List<Map<String, String>> chatHistory,
  required String Function() gameStateContextBuilder,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => SageChatSheet(
      chatHistory: chatHistory,
      gameStateContextBuilder: gameStateContextBuilder,
    ),
  );
}

class SageChatSheet extends StatefulWidget {
  final List<Map<String, String>> chatHistory;
  final String Function() gameStateContextBuilder;

  const SageChatSheet({
    super.key,
    required this.chatHistory,
    required this.gameStateContextBuilder,
  });

  @override
  State<SageChatSheet> createState() => _SageChatSheetState();
}

class _SageChatSheetState extends State<SageChatSheet>
    with SingleTickerProviderStateMixin {
  static const Color _bgColor = Color(0xFF11131A);
  static const Color _cardColor = Color(0xFF1C202B);
  static const Color _sageColor = Color(0xFF9D7BFF);
  static const Color _goldColor = Color(0xFFFFB703);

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
    )..repeat(reverse: true);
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
        curve: Curves.easeOutCubic,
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
          color: _bgColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(
            top: BorderSide(color: Color(0x559D7BFF), width: 1.5),
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            _buildHeader(),
            const Divider(height: 1, color: Colors.white10),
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
              return Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [_sageColor, Color(0xFF5E60CE)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _sageColor.withValues(
                        alpha: 0.25 + (0.25 * _pulseController.value),
                      ),
                      blurRadius: 12 + (6 * _pulseController.value),
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: child,
              );
            },
            child: const Icon(
              Icons.auto_awesome,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sage Penasihat',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Ahli Strategi Quest • Siap Memandu',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: _sageColor,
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
                Icons.refresh_rounded,
                size: 20,
                color: Colors.white54,
              ),
            ),
          IconButton(
            tooltip: 'Tutup',
            onPressed: () => Navigator.pop(context),
            icon: const Icon(
              Icons.close_rounded,
              size: 22,
              color: Colors.white60,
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
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: _cardColor,
                shape: BoxShape.circle,
                border: Border.all(
                  color: _sageColor.withValues(alpha: 0.4),
                  width: 1.5,
                ),
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                color: _sageColor,
                size: 34,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Menara Konsultasi Sage',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tanyakan urutan quest terbaik berdasarkan tenggat waktu dan sisa HP Boss. Sage membaca kondisi arena secara langsung.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Colors.white60,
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
            backgroundColor: _cardColor,
            side: BorderSide(color: _sageColor.withValues(alpha: 0.35)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(99),
            ),
            label: Text(
              prompt,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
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
                style: const TextStyle(fontSize: 14, color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Tanya taktik ke Sage...',
                  hintStyle: const TextStyle(
                    fontSize: 13,
                    color: Colors.white38,
                  ),
                  filled: true,
                  fillColor: _cardColor,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: _sageColor,
                      width: 1.4,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            FilledButton(
              onPressed: _isSending ? null : () => _sendMessage(),
              style: FilledButton.styleFrom(
                backgroundColor: _goldColor,
                foregroundColor: Colors.black,
                disabledBackgroundColor: Colors.white12,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(14),
                minimumSize: const Size(48, 48),
              ),
              child: _isSending
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white54,
                      ),
                    )
                  : const Icon(Icons.send_rounded, size: 20),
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
      curve: Curves.easeOutCubic,
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - value)),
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
            color: isUser
                ? const Color(0xFFFFB703).withValues(alpha: 0.18)
                : const Color(0xFF1C202B),
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(isUser ? 16 : 4),
              bottomRight: Radius.circular(isUser ? 4 : 16),
            ),
            border: Border.all(
              color: isUser
                  ? const Color(0xFFFFB703).withValues(alpha: 0.5)
                  : const Color(0xFF9D7BFF).withValues(alpha: 0.35),
            ),
          ),
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13.5,
              color: Colors.white,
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
          color: const Color(0xFF1C202B),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFF9D7BFF).withValues(alpha: 0.35),
          ),
        ),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (index) {
                final phase = (_controller.value - (index * 0.2)) % 1.0;
                final opacity = phase < 0.5 ? 0.35 + (phase * 1.3) : 1.0 - ((phase - 0.5) * 1.3);
                return Container(
                  width: 7,
                  height: 7,
                  margin: EdgeInsets.only(right: index < 2 ? 5 : 0),
                  decoration: BoxDecoration(
                    color: const Color(
                      0xFF9D7BFF,
                    ).withValues(alpha: opacity.clamp(0.25, 1.0)),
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
