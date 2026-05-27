import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/theme/app_spacing.dart';
import '../../state/analysis_provider.dart';
import '../chat/widgets/analysis_result_card.dart';

/// 분석 사례 상세. 원본 입력 + 분석 결과 카드를 함께 보여준다.
class CaseDetailScreen extends StatelessWidget {
  const CaseDetailScreen({super.key, required this.caseId});

  final String caseId;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AnalysisProvider>();
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    final match = provider.cases.where((c) => c.id == caseId);
    if (match.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('삭제된 사례입니다.')),
      );
    }
    final item = match.first;

    return Scaffold(
      appBar: AppBar(
        title: const Text('분석 결과'),
        actions: [
          IconButton(
            tooltip: '삭제',
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              await context.read<AnalysisProvider>().deleteCase(item.id);
              if (context.mounted) Navigator.of(context).pop();
            },
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Text('분석 일시 · ${timeAgo(item.createdAt)}',
                  style: textTheme.labelMedium),
              const SizedBox(height: AppSpacing.sm),
              Text('입력한 내용', style: textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Text(item.inputText, style: textTheme.bodyLarge),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('AI 분석 결과', style: textTheme.titleMedium),
              AnalysisResultCard(result: item),
            ],
          ),
        ),
      ),
    );
  }
}
