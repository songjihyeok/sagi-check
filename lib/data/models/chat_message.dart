import 'analysis_case.dart';

enum ChatRole { user, bot }

/// 챗봇 화면의 메시지 1건.
/// 봇 메시지는 분석 결과 카드(analysis)를 함께 가질 수 있다.
class ChatMessage {
  ChatMessage({
    required this.id,
    required this.role,
    required this.text,
    this.analysis,
    this.isLoading = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  final String id;
  final ChatRole role;
  final String text;

  /// 봇이 분석을 완료한 경우의 결과(있으면 결과 카드 렌더).
  final AnalysisCase? analysis;

  /// "분석 중..." 로딩 버블 여부.
  final bool isLoading;

  final DateTime createdAt;

  bool get isUser => role == ChatRole.user;
}
