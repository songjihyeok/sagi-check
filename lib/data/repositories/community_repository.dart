import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/community_post.dart';

/// 커뮤니티 게시글을 로컬에 영속화. 최초 실행 시 예시 글을 시드한다.
class CommunityRepository {
  static const _key = 'community_posts_v1';

  Future<List<CommunityPost>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) {
      final seed = _seed();
      await save(seed);
      return seed;
    }
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => CommunityPost.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> save(List<CommunityPost> posts) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(posts.map((p) => p.toJson()).toList());
    await prefs.setString(_key, raw);
  }

  List<CommunityPost> _seed() {
    final now = DateTime.now();
    return [
      CommunityPost(
        id: 'seed-1',
        title: '중고나라 아이폰 거래, 선입금 후 잠수 탔어요',
        body: '시세보다 20만원 싸게 올라와서 연락했는데 "예약자가 많다"며 '
            '선입금부터 요구하더라고요. 입금하자마자 차단당했습니다. '
            '계좌번호 더치트에 등록해뒀으니 다들 조심하세요.',
        scamType: '중고거래',
        author: '익명_2913',
        createdAt: now.subtract(const Duration(hours: 3)),
        likes: 42,
        comments: [
          PostComment(
            id: 'c1',
            author: '익명_5521',
            text: '저도 비슷한 계좌로 당했어요. 신고했습니다.',
            createdAt: now.subtract(const Duration(hours: 2)),
          ),
        ],
      ),
      CommunityPost(
        id: 'seed-2',
        title: '검찰 사칭 전화 "안전계좌로 이체하라"',
        body: '02로 시작하는 번호로 전화 와서 본인 명의가 범죄에 연루됐다며 '
            '안전계좌로 돈을 옮기라고 했어요. 끊고 검찰청 대표번호로 확인하니 '
            '그런 일 없다고 합니다. 진짜 정교하니 다들 주의하세요.',
        scamType: '보이스피싱',
        author: '익명_7740',
        createdAt: now.subtract(const Duration(days: 1, hours: 2)),
        likes: 88,
        comments: const [],
      ),
      CommunityPost(
        id: 'seed-3',
        title: '코인 리딩방 "원금보장 수익률 30%" 결국 출금 불가',
        body: '오픈채팅 리딩방에서 처음엔 소액 수익이 나길래 믿고 크게 넣었는데, '
            '출금하려니 세금·수수료를 또 입금하라고 하네요. 전형적인 수법이었어요.',
        scamType: '투자',
        author: '익명_1188',
        createdAt: now.subtract(const Duration(days: 2)),
        likes: 65,
        comments: const [],
      ),
    ];
  }
}
