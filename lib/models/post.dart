class Post {
  const Post({
    required this.id,
    required this.authorId,
    required this.authorNickname,
    required this.title,
    required this.content,
    required this.createdAt,
    this.commentCount = 0,
  });

  final String id;
  final String authorId;
  final String authorNickname;
  final String title;
  final String content;
  final DateTime createdAt;
  final int commentCount;

  Map<String, dynamic> toJson() => {
        'id': id,
        'authorId': authorId,
        'authorNickname': authorNickname,
        'title': title,
        'content': content,
        'createdAt': createdAt.toIso8601String(),
        'commentCount': commentCount,
      };

  factory Post.fromJson(Map<String, dynamic> json) => Post(
        id: json['id'] as String,
        authorId: json['authorId'] as String,
        authorNickname: json['authorNickname'] as String,
        title: json['title'] as String,
        content: json['content'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        commentCount: json['commentCount'] as int? ?? 0,
      );

  Post copyWith({int? commentCount}) => Post(
        id: id,
        authorId: authorId,
        authorNickname: authorNickname,
        title: title,
        content: content,
        createdAt: createdAt,
        commentCount: commentCount ?? this.commentCount,
      );
}
