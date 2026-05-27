import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../data/models/community_post.dart';
import '../data/repositories/community_repository.dart';

/// 커뮤니티(사기 사례 게시) 상태.
class CommunityProvider extends ChangeNotifier {
  CommunityProvider({CommunityRepository? repository})
      : _repo = repository ?? CommunityRepository();

  final CommunityRepository _repo;
  static const _uuid = Uuid();

  final List<CommunityPost> _posts = [];
  bool _loading = true;

  bool get loading => _loading;
  List<CommunityPost> get posts => List.unmodifiable(_posts);

  /// 유형 필터(null이면 전체).
  String? _filter;
  String? get filter => _filter;

  List<CommunityPost> get visiblePosts {
    final list = _filter == null
        ? _posts
        : _posts.where((p) => p.scamType == _filter).toList();
    return list..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> init() async {
    _loading = true;
    notifyListeners();
    _posts
      ..clear()
      ..addAll(await _repo.load());
    _loading = false;
    notifyListeners();
  }

  void setFilter(String? type) {
    _filter = type;
    notifyListeners();
  }

  Future<CommunityPost> addPost({
    required String title,
    required String body,
    required String scamType,
  }) async {
    final post = CommunityPost(
      id: _uuid.v4(),
      title: title.trim(),
      body: body.trim(),
      scamType: scamType,
      author: '익명_${_uuid.v4().substring(0, 4)}',
      createdAt: DateTime.now(),
    );
    _posts.insert(0, post);
    await _repo.save(_posts);
    notifyListeners();
    return post;
  }

  Future<void> toggleLike(String id) async {
    final p = _posts.firstWhere((e) => e.id == id);
    p.likedByMe = !p.likedByMe;
    p.likes += p.likedByMe ? 1 : -1;
    await _repo.save(_posts);
    notifyListeners();
  }

  Future<void> addComment(String postId, String text) async {
    final p = _posts.firstWhere((e) => e.id == postId);
    p.comments.add(
      PostComment(
        id: _uuid.v4(),
        author: '익명_${_uuid.v4().substring(0, 4)}',
        text: text.trim(),
        createdAt: DateTime.now(),
      ),
    );
    await _repo.save(_posts);
    notifyListeners();
  }

  CommunityPost? byId(String id) {
    for (final p in _posts) {
      if (p.id == id) return p;
    }
    return null;
  }
}
