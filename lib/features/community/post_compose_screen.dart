import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/scam_types.dart';
import '../../core/theme/app_spacing.dart';
import '../../state/community_provider.dart';

/// 사기 사례 작성 화면. 라벨은 항상 표시(placeholder-only 금지),
/// 검증 메시지는 필드 아래에, 전송 중에는 버튼 비활성.
class PostComposeScreen extends StatefulWidget {
  const PostComposeScreen({super.key});

  @override
  State<PostComposeScreen> createState() => _PostComposeScreenState();
}

class _PostComposeScreenState extends State<PostComposeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  String _scamType = kScamTypes.first.label;
  bool _submitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _submitting) return;
    setState(() => _submitting = true);
    await context.read<CommunityProvider>().addPost(
          title: _titleController.text,
          body: _bodyController.text,
          scamType: _scamType,
        );
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('사기 사례 공유')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  Text('사기 유형', style: textTheme.labelLarge),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: kScamTypes.map((t) {
                      final selected = _scamType == t.label;
                      return ChoiceChip(
                        avatar: Icon(t.icon, size: 16),
                        label: Text(t.label),
                        selected: selected,
                        onSelected: (_) => setState(() => _scamType = t.label),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text('제목', style: textTheme.labelLarge),
                  const SizedBox(height: AppSpacing.xs),
                  TextFormField(
                    controller: _titleController,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    maxLength: 60,
                    decoration: const InputDecoration(
                      hintText: '예: 중고나라 선입금 후 잠수',
                    ),
                    validator: (v) => (v == null || v.trim().length < 2)
                        ? '제목을 2자 이상 입력해 주세요.'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text('내용', style: textTheme.labelLarge),
                  const SizedBox(height: AppSpacing.xs),
                  TextFormField(
                    controller: _bodyController,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    minLines: 6,
                    maxLines: 12,
                    decoration: const InputDecoration(
                      hintText: '어떻게 접근했고 어떤 피해가 있었는지 적어주세요. '
                          '계좌·연락처 등은 개인정보에 유의하세요.',
                    ),
                    validator: (v) => (v == null || v.trim().length < 10)
                        ? '내용을 10자 이상 입력해 주세요.'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton(
                    onPressed: _submitting ? null : _submit,
                    child: _submitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child:
                                CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('공유하기'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
