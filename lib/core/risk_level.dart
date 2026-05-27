import 'package:flutter/material.dart';

import 'theme/app_colors.dart';

/// 사기 위험도 4단계. 점수(0~100)와 매핑된다.
enum RiskLevel {
  safe(label: '안전', icon: Icons.verified_user_outlined, minScore: 0),
  caution(label: '주의', icon: Icons.info_outline, minScore: 30),
  danger(label: '위험', icon: Icons.warning_amber_rounded, minScore: 55),
  critical(label: '매우 위험', icon: Icons.report_gmailerrorred, minScore: 80);

  const RiskLevel({
    required this.label,
    required this.icon,
    required this.minScore,
  });

  final String label;
  final IconData icon;
  final int minScore;

  /// 0~100 점수를 단계로 변환.
  static RiskLevel fromScore(int score) {
    if (score >= RiskLevel.critical.minScore) return RiskLevel.critical;
    if (score >= RiskLevel.danger.minScore) return RiskLevel.danger;
    if (score >= RiskLevel.caution.minScore) return RiskLevel.caution;
    return RiskLevel.safe;
  }

  /// 테마의 RiskColors에서 해당 단계 색을 가져온다.
  Color color(BuildContext context) {
    final c = Theme.of(context).extension<RiskColors>() ?? RiskColors.light;
    return switch (this) {
      RiskLevel.safe => c.safe,
      RiskLevel.caution => c.caution,
      RiskLevel.danger => c.danger,
      RiskLevel.critical => c.critical,
    };
  }
}
