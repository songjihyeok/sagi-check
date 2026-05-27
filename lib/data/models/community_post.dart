/// 커뮤니티에 올라온 사기 사례 게시글.
class CommunityPost {
  CommunityPost({
    required this.id,
    required this.title,
    required this.body,
    required this.scamType,
    required this.author,
    required this.createdAt,
    this.likes = 0,
    this.likedByMe = false,
    List<PostComment>? comments,
  }) : comments = comments ?? <PostComment>[];

  final String id;
  final String title;
  final String body;

  /// 사기 유형 태그(예: 중고거래, 투자, 보이스피싱 ...).
  final String scamType;
  final String author;
  final DateTime createdAt;

  int likes;
  bool likedByMe;
  final List<PostComment> comments;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'scamType': scamType,
        'author': author,
        'createdAt': createdAt.toIso8601String(),
        'likes': likes,
        'likedByMe': likedByMe,
        'comments': comments.map((c) => c.toJson()).toList(),
      };

  factory CommunityPost.fromJson(Map<String, dynamic> json) => CommunityPost(
        id: json['id'] as String,
        title: json['title'] as String,
        body: json['body'] as String,
        scamType: json['scamType'] as String,
        author: json['author'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        likes: json['likes'] as int? ?? 0,
        likedByMe: json['likedByMe'] as bool? ?? false,
        comments: (json['comments'] as List? ?? [])
            .map((e) => PostComment.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class PostComment {
  PostComment({
    required this.id,
    required this.author,
    required this.text,
    required this.createdAt,
  });

  final String id;
  final String author;
  final String text;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'author': author,
        'text': text,
        'createdAt': createdAt.toIso8601String(),
      };

  factory PostComment.fromJson(Map<String, dynamic> json) => PostComment(
        id: json['id'] as String,
        author: json['author'] as String,
        text: json['text'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
