class User {
  const User({
    required this.id,
    required this.email,
    required this.nickname,
    this.bio = '',
    required this.createdAt,
  });

  final String id;
  final String email;
  final String nickname;
  final String bio;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'nickname': nickname,
        'bio': bio,
        'createdAt': createdAt.toIso8601String(),
      };

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'] as String,
        email: json['email'] as String,
        nickname: json['nickname'] as String,
        bio: json['bio'] as String? ?? '',
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  User copyWith({
    String? nickname,
    String? bio,
  }) =>
      User(
        id: id,
        email: email,
        nickname: nickname ?? this.nickname,
        bio: bio ?? this.bio,
        createdAt: createdAt,
      );
}
