import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_spacing.dart';
import '../../state/analysis_provider.dart';
import 'widgets/chat_input.dart';
import 'widgets/message_bubble.dart';

/// 기능1: 사기 사례를 입력하면 챗봇 형식으로 AI가 분석/답변하는 화면.
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _scrollController = ScrollController();

  // 예시(빠른 입력) 칩 — 빈 화면에서 무엇을 할지 알려준다.
  static const _samples = [
    '검찰인데 당신 명의가 범죄에 연루됐으니 안전계좌로 이체하세요',
    '중고로 아이폰 파는데 예약금 먼저 입금해주시면 보내드려요',
    '[Web발신] 택배 미수령 주소지 확인 bit.ly/abcd 클릭',
  ];

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _send(String text) async {
    final provider = context.read<AnalysisProvider>();
    await provider.sendCase(text);
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AnalysisProvider>();
    final messages = provider.messages;
    _scrollToBottom();

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI 사기 분석'),
        actions: [
          IconButton(
            tooltip: '대화 초기화',
            onPressed: provider.busy
                ? null
                : () => context.read<AnalysisProvider>().resetChat(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.sm,
                  ),
                  itemCount: messages.length + 1,
                  itemBuilder: (context, i) {
                    if (i < messages.length) {
                      return MessageBubble(message: messages[i]);
                    }
                    // 첫 화면(봇 인사만 있을 때) 예시 칩 노출.
                    if (messages.length <= 1) return _sampleChips(context);
                    return const SizedBox(height: AppSpacing.xs);
                  },
                ),
              ),
            ),
          ),
          ChatInput(busy: provider.busy, onSend: _send),
        ],
      ),
    );
  }

  Widget _sampleChips(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('이렇게 입력해 보세요',
              style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: _samples
                .map(
                  (s) => ActionChip(
                    label: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 280),
                      child: Text(s, maxLines: 2, overflow: TextOverflow.ellipsis),
                    ),
                    avatar: const Icon(Icons.bolt, size: 18),
                    onPressed: () => _send(s),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
