import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/scam_types.dart';
import '../../core/theme/app_spacing.dart';
import '../../state/community_provider.dart';
import '../../widgets/empty_state.dart';
import 'post_compose_screen.dart';
import 'post_detail_screen.dart';
import 'widgets/post_card.dart';

/// 기능2: 사기 사례를 공유하는 커뮤니티(목록 + 유형 필터 + 글쓰기).
class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CommunityProvider>();
    final posts = provider.visiblePosts;

    return Scaffold(
      appBar: AppBar(title: const Text('커뮤니티')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCompose(context),
        icon: const Icon(Icons.edit_outlined),
        label: const Text('사례 공유'),
      ),
      body: Column(
        children: [
          _filterBar(context, provider),
          Expanded(
            child: provider.loading
                ? const Center(child: CircularProgressIndicator())
                : posts.isEmpty
                    ? EmptyState(
                        icon: Icons.forum_outlined,
                        title: '아직 사례가 없어요',
                        message: '겪으신 사기 사례를 공유해 다른 사람의 피해를 막아주세요.',
                        action: FilledButton.icon(
                          onPressed: () => _openCompose(context),
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('첫 사례 공유하기'),
                        ),
                      )
                    : Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                              maxWidth: AppSpacing.maxContentWidth),
                          child: ListView.separated(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.md,
                              AppSpacing.xs,
                              AppSpacing.md,
                              AppSpacing.xxl + AppSpacing.lg,
                            ),
                            itemCount: posts.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: AppSpacing.sm),
                            itemBuilder: (context, i) {
                              final post = posts[i];
                              return PostCard(
                                post: post,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        PostDetailScreen(postId: post.id),
                                  ),
                                ),
                                onLike: () => context
                                    .read<CommunityProvider>()
                                    .toggleLike(post.id),
                              );
                            },
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _filterBar(BuildContext context, CommunityProvider provider) {
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        children: [
          _chip(context, provider, label: '전체', value: null),
          for (final t in kScamTypes)
            _chip(context, provider, label: t.label, value: t.label),
        ],
      ),
    );
  }

  Widget _chip(
    BuildContext context,
    CommunityProvider provider, {
    required String label,
    required String? value,
  }) {
    final selected = provider.filter == value;
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.xs),
      child: Center(
        child: FilterChip(
          label: Text(label),
          selected: selected,
          onSelected: (_) =>
              context.read<CommunityProvider>().setFilter(selected ? null : value),
        ),
      ),
    );
  }

  Future<void> _openCompose(BuildContext context) async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const PostComposeScreen()),
    );
    if (created == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('사례가 공유되었어요. 감사합니다!')),
      );
    }
  }
}
