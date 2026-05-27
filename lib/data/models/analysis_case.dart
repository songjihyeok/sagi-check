import '../../core/risk_level.dart';

/// AI가 분석한 사기 사례 1건의 결과.
class AnalysisCase {
  AnalysisCase({
    required this.id,
    required this.inputText,
    required this.scamType,
    required this.riskScore,
    required this.summary,
    required this.redFlags,
    required this.recommendations,
    required this.createdAt,
  });

  final String id;

  /// 사용자가 입력한 원본 사례 내용.
  final String inputText;

  /// 추정 사기 유형(예: 보이스피싱, 중고거래 사기 등).
  final String scamType;

  /// 0~100 위험 점수.
  final int riskScore;

  /// 한 줄 요약 진단.
  final String summary;

  /// 감지된 위험 신호 목록.
  final List<String> redFlags;

  /// 권장 대응 방법.
  final List<String> recommendations;

  final DateTime createdAt;

  RiskLevel get riskLevel => RiskLevel.fromScore(riskScore);

  Map<String, dynamic> toJson() => {
        'id': id,
        'inputText': inputText,
        'scamType': scamType,
        'riskScore': riskScore,
        'summary': summary,
        'redFlags': redFlags,
        'recommendations': recommendations,
        'createdAt': createdAt.toIso8601String(),
      };

  factory AnalysisCase.fromJson(Map<String, dynamic> json) => AnalysisCase(
        id: json['id'] as String,
        inputText: json['inputText'] as String,
        scamType: json['scamType'] as String,
        riskScore: json['riskScore'] as int,
        summary: json['summary'] as String,
        redFlags: (json['redFlags'] as List).cast<String>(),
        recommendations: (json['recommendations'] as List).cast<String>(),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
