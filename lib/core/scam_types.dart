import 'package:flutter/material.dart';

/// 커뮤니티/필터에서 사용하는 사기 유형 카탈로그.
class ScamType {
  const ScamType(this.label, this.icon);
  final String label;
  final IconData icon;
}

const List<ScamType> kScamTypes = [
  ScamType('중고거래', Icons.shopping_bag_outlined),
  ScamType('보이스피싱', Icons.phone_in_talk_outlined),
  ScamType('투자', Icons.trending_up),
  ScamType('스미싱', Icons.sms_outlined),
  ScamType('메신저피싱', Icons.chat_bubble_outline),
  ScamType('로맨스', Icons.favorite_border),
  ScamType('대출', Icons.account_balance_outlined),
  ScamType('기타', Icons.more_horiz),
];

IconData iconForScamType(String label) {
  for (final t in kScamTypes) {
    if (t.label == label) return t.icon;
  }
  return Icons.label_outline;
}
