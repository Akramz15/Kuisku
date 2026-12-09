import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static const String _keyThemeMode = 'theme_mode';
  static const String _keyDefaultQuizAmount = 'default_quiz_amount';
  static const String _keyDefaultDifficulty = 'default_difficulty';
  static const String _keyEnableQuizTimer = 'enable_quiz_timer';
  static const String _keyAutoShuffleCards = 'auto_shuffle_cards';
  static const String _keyEnableHaptics = 'enable_haptics';
  static const String _keyTranslateTriviaId = 'translate_trivia_id';
  static const String _keyLastSyncedAt = 'last_synced_at';
  static const String _keyLocalUserJson = 'local_active_user';
  static const String _keyLocalAccountsJson = 'local_accounts_store';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _instance() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<ThemeMode> getThemeMode() async {
    final prefs = await _instance();
    final raw = prefs.getString(_keyThemeMode) ?? 'system';
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final prefs = await _instance();
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await prefs.setString(_keyThemeMode, value);
  }

  Future<int> getDefaultQuizAmount() async {
    final prefs = await _instance();
    return prefs.getInt(_keyDefaultQuizAmount) ?? 10;
  }

  Future<void> setDefaultQuizAmount(int amount) async {
    final prefs = await _instance();
    await prefs.setInt(_keyDefaultQuizAmount, amount);
  }

  Future<String> getDefaultDifficulty() async {
    final prefs = await _instance();
    return prefs.getString(_keyDefaultDifficulty) ?? 'any';
  }

  Future<void> setDefaultDifficulty(String difficulty) async {
    final prefs = await _instance();
    await prefs.setString(_keyDefaultDifficulty, difficulty);
  }

  Future<bool> getEnableQuizTimer() async {
    final prefs = await _instance();
    return prefs.getBool(_keyEnableQuizTimer) ?? true;
  }

  Future<void> setEnableQuizTimer(bool enabled) async {
    final prefs = await _instance();
    await prefs.setBool(_keyEnableQuizTimer, enabled);
  }

  Future<bool> getAutoShuffleCards() async {
    final prefs = await _instance();
    return prefs.getBool(_keyAutoShuffleCards) ?? false;
  }

  Future<void> setAutoShuffleCards(bool enabled) async {
    final prefs = await _instance();
    await prefs.setBool(_keyAutoShuffleCards, enabled);
  }

  Future<bool> getEnableHaptics() async {
    final prefs = await _instance();
    return prefs.getBool(_keyEnableHaptics) ?? true;
  }

  Future<void> setEnableHaptics(bool enabled) async {
    final prefs = await _instance();
    await prefs.setBool(_keyEnableHaptics, enabled);
  }

  Future<bool> getTranslateTriviaToIndonesian() async {
    final prefs = await _instance();
    return prefs.getBool(_keyTranslateTriviaId) ?? true;
  }

  Future<void> setTranslateTriviaToIndonesian(bool enabled) async {
    final prefs = await _instance();
    await prefs.setBool(_keyTranslateTriviaId, enabled);
  }

  Future<DateTime?> getLastSyncedAt() async {
    final prefs = await _instance();
    final raw = prefs.getString(_keyLastSyncedAt);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  Future<void> setLastSyncedAt(DateTime time) async {
    final prefs = await _instance();
    await prefs.setString(_keyLastSyncedAt, time.toIso8601String());
  }

  Future<String?> getLocalUserJson() async {
    final prefs = await _instance();
    return prefs.getString(_keyLocalUserJson);
  }

  Future<void> setLocalUserJson(String? json) async {
    final prefs = await _instance();
    if (json == null) {
      await prefs.remove(_keyLocalUserJson);
    } else {
      await prefs.setString(_keyLocalUserJson, json);
    }
  }

  Future<String?> getLocalAccountsJson() async {
    final prefs = await _instance();
    return prefs.getString(_keyLocalAccountsJson);
  }

  Future<void> setLocalAccountsJson(String json) async {
    final prefs = await _instance();
    await prefs.setString(_keyLocalAccountsJson, json);
  }
}
