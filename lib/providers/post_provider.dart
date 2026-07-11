import 'package:flutter/foundation.dart';

import '../models/comment.dart';
import '../models/post.dart';
import '../services/post_service.dart';

class PostProvider extends ChangeNotifier {
  PostProvider(this._postService);

  final PostService _postService;

  List<Post> _posts = [];
  bool _isLoading = false;
  String? _error;

  List<Post> get posts => _posts;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> init() async {
    await _postService.seedSampleDataIfNeeded();
    await loadPosts();
  }

  Future<void> loadPosts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _posts = await _postService.getPosts();
    } catch (e) {
      _error = '게시글을 불러오지 못했습니다.';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<Post?> getPost(String postId) => _postService.getPost(postId);

  Future<List<Comment>> getComments(String postId) =>
      _postService.getComments(postId);

  Future<bool> createPost({
    required String authorId,
    required String authorNickname,
    required String title,
    required String content,
  }) async {
    _error = await _postService.createPost(
      authorId: authorId,
      authorNickname: authorNickname,
      title: title,
      content: content,
    );
    if (_error != null) {
      notifyListeners();
      return false;
    }
    await loadPosts();
    return true;
  }

  Future<bool> addComment({
    required String postId,
    required String authorId,
    required String authorNickname,
    required String content,
  }) async {
    _error = await _postService.addComment(
      postId: postId,
      authorId: authorId,
      authorNickname: authorNickname,
      content: content,
    );
    if (_error != null) {
      notifyListeners();
      return false;
    }
    await loadPosts();
    return true;
  }
}
