import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/scam_types.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/community_post.dart';
import '../../state/community_provider.dart';

/// 게시글 상세 + 댓글.
class PostDetailScreen extends StatefulWidget {
  const PostDetailScreen({super.key, required this.postId});

  final String postId;

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final _commentController = TextEditingController();
  final _focus = FocusNode();
  bool _sending = false;

  @override
  void dispose() {
    _commentController.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _sendComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    await context.read<CommunityProvider>().addComment(widget.postId, text);
    _commentController.clear();
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CommunityProvider>();
    final post = provider.byId(widget.postId);
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    if (post == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('삭제된 게시글입니다.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('사례 상세')),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: [
                    Row(
                      children: [
                        Icon(iconForScamType(post.scamType),
                            size: 18, color: scheme.primary),
                        const SizedBox(width: AppSpacing.xxs),
                        Text(post.scamType,
                            style: textTheme.labelLarge
                                ?.copyWith(color: scheme.primary)),
                        const Spacer(),
                        Text(timeAgo(post.createdAt),
                            style: textTheme.labelMedium),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(post.title, style: textTheme.headlineSmall),
                    const SizedBox(height: AppSpacing.xs),
                    Text(post.author, style: textTheme.labelMedium),
                    const Divider(height: AppSpacing.xl),
                    Text(post.body, style: textTheme.bodyLarge),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => context
                              .read<CommunityProvider>()
                              .toggleLike(post.id),
                          icon: Icon(
                            post.likedByMe
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: post.likedByMe ? scheme.error : null,
                          ),
                          label: Text('도움됐어요 ${post.likes}'),
                        ),
                      ],
                    ),
                    const Divider(height: AppSpacing.xl),
                    Text('댓글 ${post.comments.length}',
                        style: textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.sm),
                    if (post.comments.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.md),
                        child: Text('첫 댓글을 남겨보세요.',
                            style: textTheme.bodyMedium),
                      )
                    else
                      ...post.comments.map((c) => _comment(context, c)),
                  ],
                ),
              ),
            ),
          ),
          _commentInput(context),
        ],
      ),
    );
  }

  Widget _comment(BuildContext context, PostComment c) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(c.author, style: textTheme.labelLarge),
              const SizedBox(width: AppSpacing.xs),
              Text(timeAgo(c.createdAt), style: textTheme.labelMedium),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(c.text, style: textTheme.bodyLarge),
        ],
      ),
    );
  }

  Widget _commentInput(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xs),
        decoration: BoxDecoration(
          color: scheme.surface,
          border: Border(top: BorderSide(color: scheme.outlineVariant)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _commentController,
                focusNode: _focus,
                minLines: 1,
                maxLines: 4,
                decoration: const InputDecoration(hintText: '댓글 달기'),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            SizedBox(
              width: AppSpacing.minTouchTarget,
              height: AppSpacing.minTouchTarget,
              child: IconButton.filled(
                onPressed: _sending ? null : _sendComment,
                icon: _sending
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send_rounded),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
