import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';

import '../core/utils/id_generator.dart';
import '../models/user_profile.dart';
import 'firebase_bootstrap.dart';
import 'firestore_service.dart';
import 'preferences_service.dart';

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthService {
  AuthService({
    required this._firestoreService,
    required this._preferencesService,
  });

  final FirestoreService _firestoreService;
  final PreferencesService _preferencesService;

  Future<UserProfile?> getCurrentUser() async {
    if (FirebaseBootstrap.isAvailable) {
      final firebaseUser = FirebaseAuth.instance.currentUser;
      if (firebaseUser == null) return null;
      final stored = await _firestoreService.getUserProfile(firebaseUser.uid);
      if (stored != null) return stored;
      final now = DateTime.now();
      return UserProfile(
        uid: firebaseUser.uid,
        displayName: firebaseUser.displayName?.trim().isNotEmpty == true
            ? firebaseUser.displayName!.trim()
            : 'Pengguna KuisKu',
        email: firebaseUser.email ?? '',
        createdAt: firebaseUser.metadata.creationTime ?? now,
        updatedAt: now,
      );
    }

    final raw = await _preferencesService.getLocalUserJson();
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return UserProfile.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<UserProfile> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final trimmedName = displayName.trim();

    if (FirebaseBootstrap.isAvailable) {
      try {
        final credential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
              email: normalizedEmail,
              password: password,
            );
        final user = credential.user;
        if (user == null) {
          throw const AuthException('Gagal membuat akun. Silakan coba lagi.');
        }
        await user.updateDisplayName(trimmedName);
        final now = DateTime.now();
        final profile = UserProfile(
          uid: user.uid,
          displayName: trimmedName,
          email: normalizedEmail,
          createdAt: now,
          updatedAt: now,
        );
        await _firestoreService.saveUserProfile(profile);
        return profile;
      } on FirebaseAuthException catch (e) {
        throw AuthException(_mapFirebaseError(e.code));
      } catch (e) {
        if (e is AuthException) rethrow;
        throw const AuthException('Terjadi kesalahan saat mendaftar.');
      }
    }

    final accounts = await _readLocalAccounts();
    if (accounts.containsKey(normalizedEmail)) {
      throw const AuthException('Email sudah terdaftar. Silakan masuk.');
    }

    final now = DateTime.now();
    final profile = UserProfile(
      uid: IdGenerator.next('local_user'),
      displayName: trimmedName,
      email: normalizedEmail,
      createdAt: now,
      updatedAt: now,
    );

    accounts[normalizedEmail] = {
      'password': password,
      'profile': profile.toMap(),
    };
    await _writeLocalAccounts(accounts);
    await _preferencesService.setLocalUserJson(jsonEncode(profile.toMap()));
    return profile;
  }

  Future<UserProfile> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    if (FirebaseBootstrap.isAvailable) {
      try {
        final credential = await FirebaseAuth.instance
            .signInWithEmailAndPassword(
              email: normalizedEmail,
              password: password,
            );
        final user = credential.user;
        if (user == null) {
          throw const AuthException('Gagal masuk. Silakan coba lagi.');
        }
        final stored = await _firestoreService.getUserProfile(user.uid);
        if (stored != null) return stored;

        final now = DateTime.now();
        final fallback = UserProfile(
          uid: user.uid,
          displayName: user.displayName?.trim().isNotEmpty == true
              ? user.displayName!.trim()
              : normalizedEmail.split('@').first,
          email: normalizedEmail,
          createdAt: user.metadata.creationTime ?? now,
          updatedAt: now,
        );
        await _firestoreService.saveUserProfile(fallback);
        return fallback;
      } on FirebaseAuthException catch (e) {
        throw AuthException(_mapFirebaseError(e.code));
      } catch (e) {
        if (e is AuthException) rethrow;
        throw const AuthException('Terjadi kesalahan saat masuk.');
      }
    }

    final accounts = await _readLocalAccounts();
    final record = accounts[normalizedEmail];
    if (record == null) {
      throw const AuthException(
        'Akun tidak ditemukan. Silakan daftar terlebih dahulu.',
      );
    }
    if (record['password'] != password) {
      throw const AuthException('Email atau kata sandi salah.');
    }

    final profile = UserProfile.fromJson(
      Map<String, dynamic>.from(record['profile'] as Map),
    );
    await _preferencesService.setLocalUserJson(jsonEncode(profile.toMap()));
    return profile;
  }

  Future<UserProfile> updateDisplayName(
    UserProfile current,
    String newDisplayName,
  ) async {
    final trimmed = newDisplayName.trim();
    final updated = current.copyWith(
      displayName: trimmed,
      updatedAt: DateTime.now(),
    );

    if (FirebaseBootstrap.isAvailable) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await user.updateDisplayName(trimmed);
      }
      await _firestoreService.saveUserProfile(updated);
      return updated;
    }

    final accounts = await _readLocalAccounts();
    final key = updated.email.toLowerCase();
    if (accounts.containsKey(key)) {
      accounts[key] = {
        'password': accounts[key]!['password'],
        'profile': updated.toMap(),
      };
      await _writeLocalAccounts(accounts);
    }
    await _preferencesService.setLocalUserJson(jsonEncode(updated.toMap()));
    return updated;
  }

  Future<void> logout() async {
    if (FirebaseBootstrap.isAvailable) {
      await FirebaseAuth.instance.signOut();
    }
    await _preferencesService.setLocalUserJson(null);
  }

  Future<Map<String, Map<String, dynamic>>> _readLocalAccounts() async {
    final raw = await _preferencesService.getLocalAccountsJson();
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map(
        (key, value) => MapEntry(key, Map<String, dynamic>.from(value as Map)),
      );
    } catch (_) {
      return {};
    }
  }

  Future<void> _writeLocalAccounts(
    Map<String, Map<String, dynamic>> accounts,
  ) async {
    await _preferencesService.setLocalAccountsJson(jsonEncode(accounts));
  }

  String _mapFirebaseError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Email sudah digunakan oleh akun lain.';
      case 'invalid-email':
        return 'Format alamat email tidak valid.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah (minimal 6 karakter).';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi tidak sesuai.';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi beberapa saat.';
      case 'network-request-failed':
        return 'Koneksi internet bermasalah. Periksa jaringan Anda.';
      default:
        return 'Autentikasi gagal ($code). Silakan coba lagi.';
    }
  }
}
