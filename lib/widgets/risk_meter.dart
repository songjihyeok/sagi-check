import 'package:flutter/material.dart';

import '../core/risk_level.dart';
import '../core/theme/app_spacing.dart';

/// 0~100 위험 점수를 보여주는 가로 게이지.
/// 진입 시 0→점수로 부드럽게 채워진다(150~300ms 범위 준수).
class RiskMeter extends StatelessWidget {
  const RiskMeter({super.key, required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    final level = RiskLevel.fromScore(score);
    final color = level.color(context);
    final track = Theme.of(context).colorScheme.surfaceContainerHighest;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(level.icon, color: color, size: 18),
            const SizedBox(width: AppSpacing.xs),
            Text(
              '위험 점수 $score / 100',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const Spacer(),
            Text(
              level.label,
              style: TextStyle(color: color, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: score / 100),
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 10,
              backgroundColor: track,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
      ],
    );
  }
}
