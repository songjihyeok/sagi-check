import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/models/analysis_case.dart';
import '../../../widgets/risk_badge.dart';

/// 분석 사례 목록의 카드. 좌측 색상 바로 위험도를 한눈에 표시.
class CaseCard extends StatelessWidget {
  const CaseCard({super.key, required this.item, required this.onTap});

  final AnalysisCase item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final color = item.riskLevel.color(context);

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 위험도 색상 바(색 + 배지 텍스트 병행).
              Container(
                width: 6,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(AppSpacing.radiusMd),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          RiskBadge(
                              level: item.riskLevel,
                              score: item.riskScore,
                              compact: true),
                          const Spacer(),
                          Text(timeAgo(item.createdAt),
                              style: textTheme.labelMedium),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(item.scamType, style: textTheme.titleMedium),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        item.inputText,
                        style: textTheme.bodyMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.xs),
                child: Icon(Icons.chevron_right,
                    color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
