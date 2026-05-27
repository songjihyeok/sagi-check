import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../core/scam_types.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/models/community_post.dart';

/// 커뮤니티 목록의 게시글 카드.
class PostCard extends StatelessWidget {
  const PostCard({
    super.key,
    required this.post,
    required this.onTap,
    required this.onLike,
  });

  final CommunityPost post;
  final VoidCallback onTap;
  final VoidCallback onLike;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _typeChip(context),
                  const Spacer(),
                  Text(timeAgo(post.createdAt), style: textTheme.labelMedium),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                post.title,
                style: textTheme.titleMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                post.body,
                style: textTheme.bodyMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Text(post.author, style: textTheme.labelMedium),
                  const Spacer(),
                  _stat(
                    context,
                    icon: post.likedByMe
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: post.likedByMe ? scheme.error : null,
                    label: '${post.likes}',
                    onTap: onLike,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  _stat(
                    context,
                    icon: Icons.mode_comment_outlined,
                    label: '${post.comments.length}',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _typeChip(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(iconForScamType(post.scamType),
              size: 14, color: scheme.onSecondaryContainer),
          const SizedBox(width: AppSpacing.xxs),
          Text(
            post.scamType,
            style: TextStyle(
              color: scheme.onSecondaryContainer,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _stat(
    BuildContext context, {
    required IconData icon,
    required String label,
    Color? color,
    VoidCallback? onTap,
  }) {
    final c = color ?? Theme.of(context).colorScheme.onSurfaceVariant;
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: c),
        const SizedBox(width: AppSpacing.xxs),
        Text(label, style: TextStyle(color: c, fontWeight: FontWeight.w600)),
      ],
    );
    if (onTap == null) return child;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      child: Padding(padding: const EdgeInsets.all(AppSpacing.xxs), child: child),
    );
  }
}
