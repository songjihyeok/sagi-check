import 'package:flutter/material.dart';

/// 브랜드 시드 및 위험도 시맨틱 컬러 정의.
/// 색상은 항상 아이콘/텍스트와 함께 사용하며(색상 단독 의존 금지),
/// 라이트/다크 각각 대비를 별도로 검증한다.
abstract final class AppColors {
  /// 신뢰감을 주는 인디고 계열 브랜드 시드.
  static const Color seed = Color(0xFF4F46E5);

  // 위험도 — 라이트 모드
  static const Color safeLight = Color(0xFF16A34A); // 안전 (green 600)
  static const Color cautionLight = Color(0xFFD97706); // 주의 (amber 600)
  static const Color dangerLight = Color(0xFFEA580C); // 위험 (orange 600)
  static const Color criticalLight = Color(0xFFDC2626); // 매우위험 (red 600)

  // 위험도 — 다크 모드(채도를 낮춘 변형, 반전 아님)
  static const Color safeDark = Color(0xFF4ADE80);
  static const Color cautionDark = Color(0xFFFBBF24);
  static const Color dangerDark = Color(0xFFFB923C);
  static const Color criticalDark = Color(0xFFF87171);
}

/// 테마에서 위험도 색을 꺼내 쓰기 위한 ThemeExtension.
@immutable
class RiskColors extends ThemeExtension<RiskColors> {
  const RiskColors({
    required this.safe,
    required this.caution,
    required this.danger,
    required this.critical,
  });

  final Color safe;
  final Color caution;
  final Color danger;
  final Color critical;

  static const RiskColors light = RiskColors(
    safe: AppColors.safeLight,
    caution: AppColors.cautionLight,
    danger: AppColors.dangerLight,
    critical: AppColors.criticalLight,
  );

  static const RiskColors dark = RiskColors(
    safe: AppColors.safeDark,
    caution: AppColors.cautionDark,
    danger: AppColors.dangerDark,
    critical: AppColors.criticalDark,
  );

  @override
  RiskColors copyWith({
    Color? safe,
    Color? caution,
    Color? danger,
    Color? critical,
  }) {
    return RiskColors(
      safe: safe ?? this.safe,
      caution: caution ?? this.caution,
      danger: danger ?? this.danger,
      critical: critical ?? this.critical,
    );
  }

  @override
  RiskColors lerp(ThemeExtension<RiskColors>? other, double t) {
    if (other is! RiskColors) return this;
    return RiskColors(
      safe: Color.lerp(safe, other.safe, t)!,
      caution: Color.lerp(caution, other.caution, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      critical: Color.lerp(critical, other.critical, t)!,
    );
  }
}
