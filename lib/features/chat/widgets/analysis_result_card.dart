import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../data/models/analysis_case.dart';
import '../../../widgets/risk_meter.dart';

/// 챗봇 답변 안에 들어가는 분석 결과 카드.
/// 위험 점수 게이지 + 사기 유형 + 위험 신호 + 대응 방법을 구조화해 보여준다.
class AnalysisResultCard extends StatelessWidget {
  const AnalysisResultCard({super.key, required this.result});

  final AnalysisCase result;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.xs),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RiskMeter(score: result.riskScore),
          const SizedBox(height: AppSpacing.md),
          _row(context, Icons.fingerprint, '추정 유형', result.scamType),
          const Divider(height: AppSpacing.lg),
          _sectionTitle(context, Icons.flag_outlined, '감지된 위험 신호'),
          const SizedBox(height: AppSpacing.xs),
          ...result.redFlags.map((f) => _bullet(context, f, scheme.error)),
          const SizedBox(height: AppSpacing.md),
          _sectionTitle(context, Icons.health_and_safety_outlined, '권장 대응 방법'),
          const SizedBox(height: AppSpacing.xs),
          ...result.recommendations
              .map((r) => _bullet(context, r, scheme.primary)),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            child: Text(
              '※ 본 분석은 참고용 AI 추정 결과입니다. 실제 피해가 우려되면 '
              '경찰청 112, 금융감독원 1332로 즉시 상담하세요.',
              style: textTheme.labelMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, IconData icon, String label, String value) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 18, color: scheme.onSurfaceVariant),
        const SizedBox(width: AppSpacing.xs),
        Text('$label  ', style: Theme.of(context).textTheme.bodyMedium),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(BuildContext context, IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.onSurface),
        const SizedBox(width: AppSpacing.xs),
        Text(title, style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }

  Widget _bullet(BuildContext context, String text, Color dotColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 7),
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
          ),
        ],
      ),
    );
  }
}
