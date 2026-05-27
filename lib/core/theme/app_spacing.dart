/// 4pt / 8dp 기반 간격 시스템 (ui-ux-pro-max 가이드).
/// 화면 전반에서 하드코딩된 숫자 대신 이 토큰만 사용한다.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  /// 콘텐츠 최대 너비(태블릿/가로 모드에서 가독성 유지).
  static const double maxContentWidth = 640;

  /// 터치 타깃 최소 크기(48dp) 및 카드 라운드.
  static const double minTouchTarget = 48;
  static const double radiusSm = 10;
  static const double radiusMd = 16;
  static const double radiusLg = 24;
}
