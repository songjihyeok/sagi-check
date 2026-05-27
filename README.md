# 사기체크 (Sagi Check)

AI가 사기 피해 사례를 분석하고, 커뮤니티로 사례를 공유하는 Flutter 앱입니다.
디자인은 **ui-ux-pro-max** 가이드(접근성·터치 타깃·시맨틱 컬러 토큰·타입 스케일·다크 모드)를 따릅니다.

## 핵심 기능

1. **AI 사기 분석 챗봇** (`lib/features/chat`)
   받은 문자·통화·거래 내용을 붙여넣으면 채팅 형식으로 AI가 답변합니다.
   위험 점수(0~100), 추정 사기 유형, 감지된 위험 신호, 권장 대응 방법을 카드로 제시합니다.

2. **커뮤니티** (`lib/features/community`)
   사기 사례를 유형별로 올리고, 목록·상세·좋아요·댓글로 공유합니다.

3. **AI 분석 사례 리스트** (`lib/features/cases`)
   챗봇으로 분석한 사례가 자동으로 쌓입니다. 위험도 배지·요약·상세 보기, 스와이프 삭제를 지원합니다.

## 실행 방법

```bash
flutter pub get
flutter run            # 연결된 기기/에뮬레이터에서 실행
# 또는
flutter run -d chrome  # 웹에서 바로 확인
```

요구 사항: Flutter 3.4 이상 (개발/검증은 Flutter 3.44.0 / Dart 3.12.0).

## 프로젝트 구조

```
lib/
├── main.dart                  # 진입점 (Provider 주입)
├── app.dart                   # MaterialApp + 테마
├── core/
│   ├── risk_level.dart        # 위험도 4단계(안전/주의/위험/매우위험)
│   ├── scam_types.dart        # 사기 유형 카탈로그
│   ├── format.dart            # 상대 시간 포맷
│   └── theme/                 # 컬러/타이포/간격/테마 토큰
├── data/
│   ├── models/                # ChatMessage, AnalysisCase, CommunityPost
│   ├── repositories/          # SharedPreferences 영속화
│   └── services/
│       └── scam_analyzer.dart # 사기 분석 엔진(아래 참고)
├── state/                     # AnalysisProvider, CommunityProvider
├── widgets/                   # RiskBadge, RiskMeter, EmptyState 등 공용
└── features/
    ├── home/                  # 하단 네비게이션 셸(3탭)
    ├── chat/                  # 기능1
    ├── community/             # 기능2
    └── cases/                 # 기능3
```

## 사기 분석 엔진 (중요)

`lib/data/services/scam_analyzer.dart`는 `ScamAnalyzer` 인터페이스로 추상화되어 있습니다.

- 현재 구현(`LocalScamAnalyzer`)은 **오프라인 키워드/패턴 기반 휴리스틱**입니다.
  보이스피싱·중고거래·투자·스미싱·메신저피싱·로맨스·대출 등 한국 주요 사기 유형을
  키워드 매칭 + 긴급/압박 가중치로 점수화합니다. API 키 없이 즉시 동작합니다.
- **실제 LLM(예: Claude API)로 교체하려면** `ScamAnalyzer`를 구현한 새 클래스를 만들고
  `AnalysisProvider(analyzer: RemoteLlmAnalyzer())`로 주입하면 됩니다. UI는 수정할 필요가 없습니다.

## ui-ux-pro-max 가이드 적용 사항

- **접근성**: 색상 단독 의존 금지 — 위험도를 색+아이콘+텍스트로 표시. 버튼/입력 최소 48dp 터치 타깃.
- **시맨틱 컬러 토큰**: 하드코딩 hex 대신 `ColorScheme` + `RiskColors` ThemeExtension 사용.
- **타입 스케일**: 12/14/16/18/24/32, 본문 16px·line-height 1.5~1.6.
- **간격**: 4/8 기반 `AppSpacing` 토큰만 사용.
- **반응형**: `maxContentWidth(640)`로 태블릿/가로 가독성 유지, SafeArea 준수.
- **다크 모드**: 라이트/다크 각각 대비 검증, 채도 낮춘 위험도 색 변형.
- **모션**: 전환 150~300ms, 위험도 게이지 280ms 채움.
- **폼**: 라벨 항상 표시, 검증 메시지는 필드 아래, blur 시 검증, 전송 중 버튼 비활성+스피너.
- **네비게이션**: 하단 탭 3개(최대 5개 권장 준수), 현재 위치 강조.

## 데이터 저장

모든 데이터는 `shared_preferences`로 기기 로컬에 저장됩니다(서버 없음).
앱을 껐다 켜도 분석 사례와 커뮤니티 글이 유지됩니다.

## 검증

```bash
flutter analyze   # No issues found!
flutter test      # 4 tests passed (분석 엔진/위험도 매핑)
flutter build web # 빌드 성공 확인됨
```

> ⚠️ 본 앱의 분석은 참고용 AI 추정입니다. 실제 피해가 우려되면 경찰청 112,
> 금융감독원 1332로 즉시 상담하세요.
