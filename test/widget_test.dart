import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sagi_check/core/risk_level.dart';
import 'package:sagi_check/data/services/scam_analyzer.dart';

void main() {
  group('LocalScamAnalyzer', () {
    final analyzer = LocalScamAnalyzer();

    test('보이스피싱 키워드는 높은 위험으로 분류된다', () async {
      final result = await analyzer.analyze(
        '검찰인데 당신 명의가 범죄에 연루됐으니 안전계좌로 이체하세요',
      );
      expect(result.scamType, contains('보이스피싱'));
      expect(result.riskScore, greaterThanOrEqualTo(55));
      expect(result.riskLevel, anyOf(RiskLevel.danger, RiskLevel.critical));
      expect(result.redFlags, isNotEmpty);
      expect(result.recommendations, isNotEmpty);
    });

    test('일반 문장은 안전/주의 수준으로 분류된다', () async {
      final result = await analyzer.analyze('오늘 저녁에 뭐 먹을까 고민중이야');
      expect(result.riskScore, lessThan(55));
    });
  });

  test('RiskLevel.fromScore 경계값 매핑', () {
    expect(RiskLevel.fromScore(0), RiskLevel.safe);
    expect(RiskLevel.fromScore(30), RiskLevel.caution);
    expect(RiskLevel.fromScore(55), RiskLevel.danger);
    expect(RiskLevel.fromScore(80), RiskLevel.critical);
  });

  test('RiskLevel은 항상 라벨과 아이콘을 가진다', () {
    for (final level in RiskLevel.values) {
      expect(level.label, isNotEmpty);
      expect(level.icon, isA<IconData>());
    }
  });
}
