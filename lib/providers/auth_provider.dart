import 'package:flutter/foundation.dart';

import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../services/firebase_bootstrap.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({required this._authService});

  final AuthService _authService;

  UserProfile? _user;
  bool _isInitializing = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  UserProfile? get user => _user;
  bool get isInitializing => _isInitializing;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null;
  bool get isCloudConnected => FirebaseBootstrap.isAvailable;

  Future<void> initialize() async {
    _isInitializing = true;
    notifyListeners();
    try {
      _user = await _authService.getCurrentUser();
    } catch (_) {
      _user = null;
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  Future<bool> login({required String email, required String password}) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _user = await _authService.login(email: email, password: password);
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Gagal masuk. Silakan coba lagi.';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _user = await _authService.register(
        displayName: displayName,
        email: email,
        password: password,
      );
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Gagal mendaftar. Silakan coba lagi.';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> updateDisplayName(String newDisplayName) async {
    final current = _user;
    if (current == null) return false;

    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _user = await _authService.updateDisplayName(current, newDisplayName);
      return true;
    } catch (_) {
      _errorMessage = 'Gagal memperbarui nama tampilan.';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.logout();
      _user = null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }
}
