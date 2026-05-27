import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_spacing.dart';
import '../../state/analysis_provider.dart';
import '../../widgets/empty_state.dart';
import 'case_detail_screen.dart';
import 'widgets/case_card.dart';

/// 기능3: 챗봇으로 분석한 사기 사례들을 모아 보여주는 리스트.
class CasesScreen extends StatelessWidget {
  const CasesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AnalysisProvider>();
    final cases = provider.cases;

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI 분석 사례'),
      ),
      body: cases.isEmpty
          ? const EmptyState(
              icon: Icons.history,
              title: '분석한 사례가 없어요',
              message: 'AI 분석 탭에서 의심스러운 내용을 분석하면\n결과가 이곳에 자동으로 쌓여요.',
            )
          : Column(
              children: [
                _summaryBar(context, cases.length, provider),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                          maxWidth: AppSpacing.maxContentWidth),
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          AppSpacing.xs,
                          AppSpacing.md,
                          AppSpacing.lg,
                        ),
                        itemCount: cases.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (context, i) {
                          final item = cases[i];
                          return Dismissible(
                            key: ValueKey(item.id),
                            direction: DismissDirection.endToStart,
                            background: _deleteBg(context),
                            onDismissed: (_) => context
                                .read<AnalysisProvider>()
                                .deleteCase(item.id),
                            child: CaseCard(
                              item: item,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      CaseDetailScreen(caseId: item.id),
                                ),
                              ),
                            ),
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

  Widget _summaryBar(
      BuildContext context, int total, AnalysisProvider provider) {
    final scheme = Theme.of(context).colorScheme;
    final highRisk =
        provider.cases.where((c) => c.riskScore >= 55).length;
    return Container(
      margin: const EdgeInsets.fromLTRB(
          AppSpacing.md, AppSpacing.sm, AppSpacing.md, 0),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Row(
        children: [
          Icon(Icons.analytics_outlined, color: scheme.onPrimaryContainer),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              '총 $total건 분석 · 위험 이상 $highRisk건',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _deleteBg(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: AppSpacing.lg),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
    );
  }
}
