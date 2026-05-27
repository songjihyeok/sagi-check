import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../data/models/chat_message.dart';
import 'analysis_result_card.dart';

/// 채팅 말풍선. 사용자/봇에 따라 정렬·색상이 다르고,
/// 봇 메시지에 분석 결과가 있으면 결과 카드를 함께 렌더한다.
class MessageBubble extends StatelessWidget {
  const MessageBubble({super.key, required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isUser = message.isUser;

    final bubbleColor = isUser ? scheme.primary : scheme.surfaceContainerHigh;
    final textColor = isUser ? scheme.onPrimary : scheme.onSurface;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) _avatar(scheme),
          if (!isUser) const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Column(
              crossAxisAlignment:
                  isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: bubbleColor,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(AppSpacing.radiusMd),
                      topRight: const Radius.circular(AppSpacing.radiusMd),
                      bottomLeft: Radius.circular(
                          isUser ? AppSpacing.radiusMd : AppSpacing.xxs),
                      bottomRight: Radius.circular(
                          isUser ? AppSpacing.xxs : AppSpacing.radiusMd),
                    ),
                  ),
                  child: message.isLoading
                      ? _typing(textColor)
                      : Text(
                          message.text,
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge
                              ?.copyWith(color: textColor),
                        ),
                ),
                if (message.analysis != null)
                  AnalysisResultCard(result: message.analysis!),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _avatar(ColorScheme scheme) {
    return CircleAvatar(
      radius: 16,
      backgroundColor: scheme.primaryContainer,
      child: Icon(Icons.shield, size: 18, color: scheme.onPrimaryContainer),
    );
  }

  Widget _typing(Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2, color: color),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text('분석 중이에요…', style: TextStyle(color: color)),
      ],
    );
  }
}
