import 'package:uuid/uuid.dart';

import '../models/comment.dart';
import '../models/post.dart';
import 'storage_service.dart';

class PostService {
  PostService({StorageService? storage}) : _storage = storage ?? StorageService();

  final StorageService _storage;
  final _uuid = const Uuid();

  Future<void> seedSampleDataIfNeeded() async {
    if (await _storage.isSeeded()) return;

    final now = DateTime.now();
    final posts = [
      Post(
        id: _uuid.v4(),
        authorId: 'sample',
        authorNickname: '커뮤니티',
        title: '커뮤니티 앱에 오신 것을 환영합니다!',
        content: '첫 게시글입니다. 자유롭게 글을 작성하고 댓글을 남겨보세요.',
        createdAt: now.subtract(const Duration(hours: 2)),
        commentCount: 1,
      ),
      Post(
        id: _uuid.v4(),
        authorId: 'sample',
        authorNickname: '개발자',
        title: 'Flutter로 만든 커뮤니티',
        content: '로그인, 게시글, 댓글, 프로필 기능을 사용할 수 있습니다.',
        createdAt: now.subtract(const Duration(hours: 1)),
        commentCount: 0,
      ),
    ];

    final comments = [
      Comment(
        id: _uuid.v4(),
        postId: posts.first.id,
        authorId: 'sample',
        authorNickname: '운영자',
        content: '반갑습니다! 좋은 하루 보내세요.',
        createdAt: now.subtract(const Duration(minutes: 30)),
      ),
    ];

    await _storage.savePosts(posts.map((p) => p.toJson()).toList());
    await _storage.saveComments(comments.map((c) => c.toJson()).toList());
    await _storage.markSeeded();
  }

  Future<List<Post>> getPosts() async {
    final raw = await _storage.getPosts();
    final posts = raw.map(Post.fromJson).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return posts;
  }

  Future<Post?> getPost(String postId) async {
    final posts = await getPosts();
    try {
      return posts.firstWhere((p) => p.id == postId);
    } catch (_) {
      return null;
    }
  }

  Future<List<Comment>> getComments(String postId) async {
    final raw = await _storage.getComments();
    final comments = raw
        .map(Comment.fromJson)
        .where((c) => c.postId == postId)
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return comments;
  }

  Future<String?> createPost({
    required String authorId,
    required String authorNickname,
    required String title,
    required String content,
  }) async {
    final trimmedTitle = title.trim();
    final trimmedContent = content.trim();

    if (trimmedTitle.isEmpty || trimmedContent.isEmpty) {
      return '제목과 내용을 입력해주세요.';
    }

    final posts = await _storage.getPosts();
    final post = Post(
      id: _uuid.v4(),
      authorId: authorId,
      authorNickname: authorNickname,
      title: trimmedTitle,
      content: trimmedContent,
      createdAt: DateTime.now(),
    );
    posts.add(post.toJson());
    await _storage.savePosts(posts);
    return null;
  }

  Future<String?> addComment({
    required String postId,
    required String authorId,
    required String authorNickname,
    required String content,
  }) async {
    final trimmedContent = content.trim();
    if (trimmedContent.isEmpty) {
      return '댓글 내용을 입력해주세요.';
    }

    final comments = await _storage.getComments();
    final comment = Comment(
      id: _uuid.v4(),
      postId: postId,
      authorId: authorId,
      authorNickname: authorNickname,
      content: trimmedContent,
      createdAt: DateTime.now(),
    );
    comments.add(comment.toJson());
    await _storage.saveComments(comments);

    final posts = await _storage.getPosts();
    final index = posts.indexWhere((p) => p['id'] == postId);
    if (index != -1) {
      final post = Post.fromJson(posts[index]);
      posts[index] = post.copyWith(commentCount: post.commentCount + 1).toJson();
      await _storage.savePosts(posts);
    }

    return null;
  }
}
