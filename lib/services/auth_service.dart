import 'package:uuid/uuid.dart';

import '../models/user.dart';
import 'storage_service.dart';

class AuthService {
  AuthService({StorageService? storage}) : _storage = storage ?? StorageService();

  final StorageService _storage;
  final _uuid = const Uuid();

  Future<User?> getCurrentUser() async {
    final userId = await _storage.getCurrentUserId();
    if (userId == null) return null;

    final users = await _storage.getUsers();
    final userJson = users.cast<Map<String, dynamic>?>().firstWhere(
          (u) => u!['id'] == userId,
          orElse: () => null,
        );
    if (userJson == null) return null;
    return User.fromJson(userJson);
  }

  Future<String?> signUp({
    required String email,
    required String password,
    required String nickname,
  }) async {
    final trimmedEmail = email.trim().toLowerCase();
    final trimmedNickname = nickname.trim();

    if (trimmedEmail.isEmpty || password.length < 4) {
      return '이메일과 비밀번호(4자 이상)를 확인해주세요.';
    }
    if (trimmedNickname.isEmpty) {
      return '닉네임을 입력해주세요.';
    }

    final users = await _storage.getUsers();
    if (users.any((u) => u['email'] == trimmedEmail)) {
      return '이미 가입된 이메일입니다.';
    }

    final user = User(
      id: _uuid.v4(),
      email: trimmedEmail,
      nickname: trimmedNickname,
      createdAt: DateTime.now(),
    );

    users.add({
      ...user.toJson(),
      'password': password,
    });
    await _storage.saveUsers(users);
    await _storage.setCurrentUserId(user.id);
    return null;
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim().toLowerCase();
    final users = await _storage.getUsers();
    final matched = users.cast<Map<String, dynamic>?>().firstWhere(
          (u) => u!['email'] == trimmedEmail && u['password'] == password,
          orElse: () => null,
        );

    if (matched == null) {
      return '이메일 또는 비밀번호가 올바르지 않습니다.';
    }

    await _storage.setCurrentUserId(matched['id'] as String);
    return null;
  }

  Future<void> logout() => _storage.setCurrentUserId(null);

  Future<String?> updateProfile({
    required String userId,
    required String nickname,
    required String bio,
  }) async {
    final trimmedNickname = nickname.trim();
    if (trimmedNickname.isEmpty) {
      return '닉네임을 입력해주세요.';
    }

    final users = await _storage.getUsers();
    final index = users.indexWhere((u) => u['id'] == userId);
    if (index == -1) return '사용자를 찾을 수 없습니다.';

    users[index] = {
      ...users[index],
      'nickname': trimmedNickname,
      'bio': bio.trim(),
    };
    await _storage.saveUsers(users);
    return null;
  }
}
