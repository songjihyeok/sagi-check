import 'package:flutter/material.dart';

import '../core/risk_level.dart';
import '../core/theme/app_spacing.dart';

/// 위험도 배지. 색상 + 아이콘 + 텍스트를 함께 써서 색맹 사용자도 구분 가능.
class RiskBadge extends StatelessWidget {
  const RiskBadge({super.key, required this.level, this.score, this.compact = false});

  final RiskLevel level;
  final int? score;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = level.color(context);
    final label = score != null ? '${level.label} · $score점' : level.label;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? AppSpacing.xs : AppSpacing.sm,
        vertical: compact ? AppSpacing.xxs : AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(level.icon, size: compact ? 14 : 16, color: color),
          const SizedBox(width: AppSpacing.xxs),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: compact ? 12 : 13,
            ),
          ),
        ],
      ),
    );
  }
}
