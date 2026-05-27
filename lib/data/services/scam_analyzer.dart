import 'dart:math';

import 'package:uuid/uuid.dart';

import '../models/analysis_case.dart';

/// 사기 분석 엔진의 추상 인터페이스.
///
/// 현재는 키워드 기반 로컬 휴리스틱([LocalScamAnalyzer])으로 동작하며,
/// 추후 서버/LLM(예: Claude API) 연동 구현으로 교체할 수 있도록 분리했다.
abstract interface class ScamAnalyzer {
  Future<AnalysisCase> analyze(String text);
}

/// 사기 유형별 탐지 규칙.
class _ScamPattern {
  const _ScamPattern({
    required this.type,
    required this.keywords,
    required this.flagsByKeyword,
    required this.recommendations,
  });

  final String type;
  final List<String> keywords;

  /// 키워드 → 사용자에게 보여줄 위험 신호 문구.
  final Map<String, String> flagsByKeyword;
  final List<String> recommendations;
}

/// 키워드/패턴 기반 오프라인 사기 분석기.
/// 외부 네트워크 없이도 즉시 동작하도록 설계되었다.
class LocalScamAnalyzer implements ScamAnalyzer {
  LocalScamAnalyzer();

  static const _uuid = Uuid();

  // 사기 유형별 시그널. 한국에서 자주 발생하는 대표 유형 위주.
  static const List<_ScamPattern> _patterns = [
    _ScamPattern(
      type: '기관 사칭 / 보이스피싱',
      keywords: [
        '검찰', '경찰', '금융감독원', '금감원', '수사', '구속', '명의도용',
        '안전계좌', '원격', '앱 설치', '앱설치', '국세청', '대포통장'
      ],
      flagsByKeyword: {
        '검찰': '수사기관(검찰)을 사칭 — 실제 기관은 전화로 계좌이체를 요구하지 않습니다.',
        '경찰': '경찰 사칭 정황 — 공문/사건번호를 전화로 통보하지 않습니다.',
        '금융감독원': '금감원 사칭 — 금감원은 자금 이체를 절대 요구하지 않습니다.',
        '금감원': '금감원 사칭 — 금감원은 자금 이체를 절대 요구하지 않습니다.',
        '안전계좌': '"안전계좌로 이체" 요구는 보이스피싱의 전형적 수법입니다.',
        '명의도용': '"명의가 도용됐다"며 불안을 조성하는 전형적 멘트입니다.',
        '원격': '원격제어 앱 설치 유도 — 휴대폰을 통째로 탈취당할 수 있습니다.',
        '앱 설치': '출처 불명 앱 설치 유도 — 악성 원격제어 앱일 수 있습니다.',
        '앱설치': '출처 불명 앱 설치 유도 — 악성 원격제어 앱일 수 있습니다.',
      },
      recommendations: [
        '전화를 즉시 끊고, 해당 기관 대표번호로 직접 다시 전화해 사실을 확인하세요.',
        '절대로 "안전계좌"로 이체하거나 OTP·인증번호를 알려주지 마세요.',
        '이미 앱을 설치했다면 즉시 삭제하고 휴대폰을 비행기 모드로 전환하세요.',
        '경찰청 112 또는 금융감독원 1332로 신고/상담하세요.',
      ],
    ),
    _ScamPattern(
      type: '중고거래 사기',
      keywords: [
        '중고', '직거래', '택배', '안전결제', '입금', '선입금', '예약금',
        '당근', '번개장터', '중고나라', '계좌이체', '송금'
      ],
      flagsByKeyword: {
        '선입금': '물품 확인 전 선입금 요구는 중고거래 사기의 핵심 신호입니다.',
        '안전결제': '가짜 안전결제 링크/페이지로 유도하는 경우가 많습니다.',
        '예약금': '"예약금 먼저" 요구는 물건 없이 돈만 받는 수법일 수 있습니다.',
        '택배': '대면 확인을 피하고 택배만 고집하면 주의가 필요합니다.',
        '계좌이체': '플랫폼 외부 계좌이체 유도는 보호를 받기 어렵습니다.',
      },
      recommendations: [
        '거래 전 더치트(thecheat.co.kr)에서 계좌·연락처를 조회하세요.',
        '가능하면 직거래 또는 플랫폼 공식 안전결제만 이용하세요.',
        '"안전결제" 링크는 직접 입력한 공식 앱/사이트에서만 접속하세요.',
        '피해 발생 시 거래내역·대화를 캡처해 경찰(112)에 신고하세요.',
      ],
    ),
    _ScamPattern(
      type: '투자 / 코인 사기',
      keywords: [
        '투자', '코인', '가상화폐', '비트코인', '리딩', '리딩방', '수익률',
        '원금보장', '고수익', '단타', '선물', '재테크', '주식', '세력', '상장'
      ],
      flagsByKeyword: {
        '원금보장': '"원금 보장 + 고수익"은 금융상품상 불가능 — 명백한 사기 신호입니다.',
        '리딩방': '단체 채팅 리딩방은 가짜 수익 인증으로 유인하는 경우가 많습니다.',
        '수익률': '비현실적 수익률 제시는 전형적 투자사기 패턴입니다.',
        '고수익': '"확정 고수익" 보장은 신뢰할 수 없습니다.',
        '코인': '비상장/이름 모를 코인 투자 유도는 출금 불가 사기 위험이 큽니다.',
      },
      recommendations: [
        '제도권 금융회사인지 금융소비자정보포털 "파인"에서 확인하세요.',
        '"원금 보장·확정 수익" 문구가 있으면 거래를 중단하세요.',
        '출금을 시도해보고, 추가 입금을 요구하면 즉시 의심하세요.',
        '금융감독원 1332로 제도권 여부를 상담하세요.',
      ],
    ),
    _ScamPattern(
      type: '스미싱 / 피싱 문자',
      keywords: [
        '링크', '클릭', 'url', 'http', '주소 확인', '택배 조회', '환급',
        '미납', '교통위반', '청첩장', '부고', '돌잔치', '재난지원금'
      ],
      flagsByKeyword: {
        '링크': '문자 속 링크 클릭 유도는 스미싱의 핵심 — 악성앱이 설치될 수 있습니다.',
        '클릭': '"지금 클릭" 등 즉시 행동을 압박하는 문구를 주의하세요.',
        '환급': '"환급/지원금"을 미끼로 개인정보를 노리는 경우가 많습니다.',
        '미납': '"요금 미납/택배 미수령" 사칭 문자가 흔합니다.',
        '청첩장': '모바일 청첩장·부고 사칭 스미싱이 급증하고 있습니다.',
      },
      recommendations: [
        '문자 속 링크는 절대 클릭하지 말고 문자를 삭제하세요.',
        '실수로 앱을 설치했다면 모바일 백신 검사 후 삭제하세요.',
        '카드사·택배사는 공식 앱/대표번호로 직접 확인하세요.',
        '118(불법스팸대응센터)로 신고할 수 있습니다.',
      ],
    ),
    _ScamPattern(
      type: '메신저 피싱 (지인 사칭)',
      keywords: [
        '엄마', '아빠', '딸', '아들', '휴대폰 고장', '액정', '문화상품권',
        '기프트카드', '인증', '대신 결제', '급하게', '카톡'
      ],
      flagsByKeyword: {
        '휴대폰 고장': '"폰이 고장났다"며 대화하는 것은 지인 사칭의 전형입니다.',
        '문화상품권': '상품권 핀번호 요구는 메신저피싱의 대표 수법입니다.',
        '대신 결제': '"대신 결제·송금해달라"는 요청은 반드시 본인 확인이 필요합니다.',
        '인증': '인증번호 대리 요청은 계정 탈취 시도일 수 있습니다.',
      },
      recommendations: [
        '반드시 가족/지인에게 직접 전화해 본인 여부를 확인하세요.',
        '상품권 핀번호·인증번호를 절대 전송하지 마세요.',
        '"급하다"는 압박일수록 한 번 더 의심하세요.',
      ],
    ),
    _ScamPattern(
      type: '로맨스 스캠',
      keywords: [
        '해외', '군인', '의사', '파병', '선물', '세관', '관세', '국제특송',
        '환전', '외국인', '결혼', '만난 적', '영상통화 거부'
      ],
      flagsByKeyword: {
        '세관': '"세관/관세 비용"을 요구하면 로맨스 스캠 가능성이 매우 높습니다.',
        '군인': '해외 파병 군인/의사 사칭은 로맨스 스캠의 흔한 설정입니다.',
        '선물': '"고가 선물을 보냈으니 비용을 내라"는 전형적 수법입니다.',
        '영상통화 거부': '얼굴 확인(영상통화)을 계속 회피하면 의심하세요.',
      },
      recommendations: [
        '만난 적 없는 상대에게 어떤 명목으로도 송금하지 마세요.',
        '영상통화로 실제 인물을 확인하세요(거부 시 위험).',
        '사진을 구글 이미지 검색으로 도용 여부를 확인하세요.',
      ],
    ),
    _ScamPattern(
      type: '대출 / 작업대출 사기',
      keywords: [
        '대출', '저금리', '한도', '신용등급', '작업', '공동인증서',
        '수수료', '보증보험료', '선이자', '대환'
      ],
      flagsByKeyword: {
        '수수료': '대출 전 수수료·보증료 선입금 요구는 불법/사기입니다.',
        '보증보험료': '정상 대출은 보증보험료를 먼저 받지 않습니다.',
        '저금리': '문자/전화로 오는 "저금리 대출" 권유는 대부분 사기입니다.',
        '공동인증서': '공동인증서·신분증 사진 요구는 명의도용 위험이 큽니다.',
      },
      recommendations: [
        '대출 실행 전 수수료를 요구하면 100% 사기로 보세요.',
        '신분증·인증서 사진을 전송하지 마세요.',
        '금융감독원 1332로 정식 금융사 여부를 확인하세요.',
      ],
    ),
  ];

  /// 긴급/압박을 나타내는 공통 가중 키워드.
  static const Map<String, String> _urgencyFlags = {
    '지금 당장': '"지금 당장" 같은 시간 압박은 판단을 흐리게 하려는 수법입니다.',
    '오늘까지': '마감 압박("오늘까지")은 사기의 흔한 심리 전술입니다.',
    '비밀': '"비밀로 하라"는 요구는 외부 확인을 막으려는 신호입니다.',
    '아무에게도': '"아무에게도 말하지 말라"는 전형적인 고립 유도입니다.',
  };

  @override
  Future<AnalysisCase> analyze(String text) async {
    // 실제 분석/통신처럼 보이도록 약간의 지연(로딩 상태 노출용).
    await Future<void>.delayed(const Duration(milliseconds: 900));

    final lower = text.toLowerCase();
    final flags = <String>[];

    // 1) 유형별 매칭 점수 계산.
    _ScamPattern? best;
    var bestHits = 0;
    final perPatternFlags = <_ScamPattern, List<String>>{};

    for (final p in _patterns) {
      var hits = 0;
      final pf = <String>[];
      for (final kw in p.keywords) {
        if (lower.contains(kw.toLowerCase())) {
          hits++;
          final f = p.flagsByKeyword[kw];
          if (f != null && !pf.contains(f)) pf.add(f);
        }
      }
      if (hits > 0) perPatternFlags[p] = pf;
      if (hits > bestHits) {
        bestHits = hits;
        best = p;
      }
    }

    // 2) 긴급/압박 가중치.
    var urgencyHits = 0;
    _urgencyFlags.forEach((kw, f) {
      if (lower.contains(kw)) {
        urgencyHits++;
        if (!flags.contains(f)) flags.add(f);
      }
    });

    // 3) 점수 산정(0~100).
    int score;
    String scamType;
    final recommendations = <String>[];

    if (best == null) {
      // 알려진 패턴이 없으면 낮은 위험 + 일반 가이드.
      score = (10 + urgencyHits * 8).clamp(0, 100);
      scamType = '식별된 전형적 패턴 없음';
      recommendations.addAll(const [
        '구체적 정황(계좌이체·링크·앱 설치 요구 등)이 있으면 다시 분석해 보세요.',
        '의심되면 송금·정보 제공을 멈추고 112(경찰) 또는 1332(금감원)에 상담하세요.',
      ]);
    } else {
      flags.insertAll(0, perPatternFlags[best] ?? const []);
      // 기본 35 + 매칭당 16 + 긴급 가중.
      score = (35 + bestHits * 16 + urgencyHits * 9).clamp(0, 100);
      // 명백한 결정타 키워드가 있으면 상한 가산.
      const fatal = ['안전계좌', '원금보장', '선입금', '세관', '수수료', '인증번호'];
      if (fatal.any((k) => lower.contains(k))) {
        score = max(score, 82);
      }
      scamType = best.type;
      recommendations.addAll(best.recommendations);
    }

    if (flags.isEmpty) {
      flags.add('뚜렷한 위험 신호는 감지되지 않았지만, 방심은 금물입니다.');
    }

    final level = _levelLabel(score);
    final summary = best == null
        ? '입력하신 내용에서 전형적인 사기 패턴은 뚜렷하지 않으나, 위험 점수 $score점($level)으로 추정됩니다.'
        : '"${best.type}" 패턴이 감지되었습니다. 위험 점수 $score점($level)으로 추정됩니다.';

    return AnalysisCase(
      id: _uuid.v4(),
      inputText: text.trim(),
      scamType: scamType,
      riskScore: score,
      summary: summary,
      redFlags: flags,
      recommendations: recommendations,
      createdAt: DateTime.now(),
    );
  }

  String _levelLabel(int score) {
    if (score >= 80) return '매우 위험';
    if (score >= 55) return '위험';
    if (score >= 30) return '주의';
    return '안전';
  }
}
