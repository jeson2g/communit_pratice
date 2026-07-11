import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const _usersKey = 'users';
  static const _postsKey = 'posts';
  static const _commentsKey = 'comments';
  static const _currentUserIdKey = 'current_user_id';
  static const _seededKey = 'seeded';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<List<Map<String, dynamic>>> getUsers() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_usersKey);
    if (raw == null) return [];
    return (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
  }

  Future<void> saveUsers(List<Map<String, dynamic>> users) async {
    final prefs = await _prefs;
    await prefs.setString(_usersKey, jsonEncode(users));
  }

  Future<List<Map<String, dynamic>>> getPosts() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_postsKey);
    if (raw == null) return [];
    return (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
  }

  Future<void> savePosts(List<Map<String, dynamic>> posts) async {
    final prefs = await _prefs;
    await prefs.setString(_postsKey, jsonEncode(posts));
  }

  Future<List<Map<String, dynamic>>> getComments() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_commentsKey);
    if (raw == null) return [];
    return (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
  }

  Future<void> saveComments(List<Map<String, dynamic>> comments) async {
    final prefs = await _prefs;
    await prefs.setString(_commentsKey, jsonEncode(comments));
  }

  Future<String?> getCurrentUserId() async {
    final prefs = await _prefs;
    return prefs.getString(_currentUserIdKey);
  }

  Future<void> setCurrentUserId(String? userId) async {
    final prefs = await _prefs;
    if (userId == null) {
      await prefs.remove(_currentUserIdKey);
    } else {
      await prefs.setString(_currentUserIdKey, userId);
    }
  }

  Future<bool> isSeeded() async {
    final prefs = await _prefs;
    return prefs.getBool(_seededKey) ?? false;
  }

  Future<void> markSeeded() async {
    final prefs = await _prefs;
    await prefs.setBool(_seededKey, true);
  }
}
