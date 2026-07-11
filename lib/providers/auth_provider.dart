import 'package:flutter/foundation.dart';

import '../models/user.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._authService);

  final AuthService _authService;

  User? _user;
  bool _isLoading = true;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _user != null;
  String? get error => _error;

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();
    _user = await _authService.getCurrentUser();
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String nickname,
  }) async {
    _error = await _authService.signUp(
      email: email,
      password: password,
      nickname: nickname,
    );
    if (_error != null) {
      notifyListeners();
      return false;
    }
    _user = await _authService.getCurrentUser();
    notifyListeners();
    return true;
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _error = await _authService.login(email: email, password: password);
    if (_error != null) {
      notifyListeners();
      return false;
    }
    _user = await _authService.getCurrentUser();
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    notifyListeners();
  }

  Future<bool> updateProfile({
    required String nickname,
    required String bio,
  }) async {
    if (_user == null) return false;
    _error = await _authService.updateProfile(
      userId: _user!.id,
      nickname: nickname,
      bio: bio,
    );
    if (_error != null) {
      notifyListeners();
      return false;
    }
    _user = await _authService.getCurrentUser();
    notifyListeners();
    return true;
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
