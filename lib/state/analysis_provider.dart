import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../data/models/analysis_case.dart';
import '../data/models/chat_message.dart';
import '../data/repositories/analysis_repository.dart';
import '../data/services/scam_analyzer.dart';

/// 챗봇 대화 흐름과 분석 사례 저장을 함께 관리하는 상태.
/// 기능1(챗봇)과 기능3(분석 사례 리스트)이 같은 데이터를 공유한다.
class AnalysisProvider extends ChangeNotifier {
  AnalysisProvider({
    ScamAnalyzer? analyzer,
    AnalysisRepository? repository,
  })  : _analyzer = analyzer ?? LocalScamAnalyzer(),
        _repo = repository ?? AnalysisRepository();

  final ScamAnalyzer _analyzer;
  final AnalysisRepository _repo;
  static const _uuid = Uuid();

  final List<ChatMessage> _messages = [];
  final List<AnalysisCase> _cases = [];
  bool _busy = false;

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  List<AnalysisCase> get cases => List.unmodifiable(_cases);
  bool get busy => _busy;

  Future<void> init() async {
    _cases
      ..clear()
      ..addAll(await _repo.load());
    _cases.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (_messages.isEmpty) {
      _messages.add(
        ChatMessage(
          id: _uuid.v4(),
          role: ChatRole.bot,
          text: '안녕하세요, 사기체크 AI예요. 😊\n'
              '받으신 문자·전화·거래 내용을 그대로 붙여넣어 주시면 '
              '사기 위험도를 분석해 드릴게요.',
        ),
      );
    }
    notifyListeners();
  }

  /// 사용자가 사례를 보내면: 사용자 버블 → 로딩 버블 → 분석 결과 버블 순으로 처리.
  Future<void> sendCase(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _busy) return;

    _busy = true;
    _messages.add(
      ChatMessage(id: _uuid.v4(), role: ChatRole.user, text: trimmed),
    );
    final loadingId = _uuid.v4();
    _messages.add(
      ChatMessage(
        id: loadingId,
        role: ChatRole.bot,
        text: '분석 중이에요…',
        isLoading: true,
      ),
    );
    notifyListeners();

    try {
      final result = await _analyzer.analyze(trimmed);

      // 로딩 버블을 결과 버블로 교체.
      final idx = _messages.indexWhere((m) => m.id == loadingId);
      final resultMsg = ChatMessage(
        id: loadingId,
        role: ChatRole.bot,
        text: result.summary,
        analysis: result,
      );
      if (idx != -1) {
        _messages[idx] = resultMsg;
      } else {
        _messages.add(resultMsg);
      }

      // 분석 사례 리스트에 저장(영속화).
      _cases.insert(0, result);
      await _repo.save(_cases);
    } catch (e) {
      final idx = _messages.indexWhere((m) => m.id == loadingId);
      final errMsg = ChatMessage(
        id: loadingId,
        role: ChatRole.bot,
        text: '분석 중 문제가 발생했어요. 잠시 후 다시 시도해 주세요.',
      );
      if (idx != -1) _messages[idx] = errMsg;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> deleteCase(String id) async {
    _cases.removeWhere((c) => c.id == id);
    await _repo.save(_cases);
    notifyListeners();
  }

  void resetChat() {
    _messages.clear();
    init();
  }
}
