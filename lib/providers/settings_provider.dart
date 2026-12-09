import 'package:flutter/material.dart';

import '../services/preferences_service.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider({required this._preferencesService});

  final PreferencesService _preferencesService;

  ThemeMode _themeMode = ThemeMode.system;
  int _defaultQuizAmount = 10;
  String _defaultDifficulty = 'any';
  bool _enableQuizTimer = true;
  bool _autoShuffleCards = false;
  bool _enableHaptics = true;
  bool _translateTriviaToIndonesian = true;
  DateTime? _lastSyncedAt;
  bool _isLoaded = false;

  ThemeMode get themeMode => _themeMode;
  int get defaultQuizAmount => _defaultQuizAmount;
  String get defaultDifficulty => _defaultDifficulty;
  bool get enableQuizTimer => _enableQuizTimer;
  bool get autoShuffleCards => _autoShuffleCards;
  bool get enableHaptics => _enableHaptics;
  bool get translateTriviaToIndonesian => _translateTriviaToIndonesian;
  DateTime? get lastSyncedAt => _lastSyncedAt;
  bool get isLoaded => _isLoaded;

  Future<void> load() async {
    _themeMode = await _preferencesService.getThemeMode();
    _defaultQuizAmount = await _preferencesService.getDefaultQuizAmount();
    _defaultDifficulty = await _preferencesService.getDefaultDifficulty();
    _enableQuizTimer = await _preferencesService.getEnableQuizTimer();
    _autoShuffleCards = await _preferencesService.getAutoShuffleCards();
    _enableHaptics = await _preferencesService.getEnableHaptics();
    _translateTriviaToIndonesian = await _preferencesService
        .getTranslateTriviaToIndonesian();
    _lastSyncedAt = await _preferencesService.getLastSyncedAt();
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _preferencesService.setThemeMode(mode);
  }

  Future<void> setDefaultQuizAmount(int amount) async {
    _defaultQuizAmount = amount;
    notifyListeners();
    await _preferencesService.setDefaultQuizAmount(amount);
  }

  Future<void> setDefaultDifficulty(String difficulty) async {
    _defaultDifficulty = difficulty;
    notifyListeners();
    await _preferencesService.setDefaultDifficulty(difficulty);
  }

  Future<void> setEnableQuizTimer(bool enabled) async {
    _enableQuizTimer = enabled;
    notifyListeners();
    await _preferencesService.setEnableQuizTimer(enabled);
  }

  Future<void> setAutoShuffleCards(bool enabled) async {
    _autoShuffleCards = enabled;
    notifyListeners();
    await _preferencesService.setAutoShuffleCards(enabled);
  }

  Future<void> setEnableHaptics(bool enabled) async {
    _enableHaptics = enabled;
    notifyListeners();
    await _preferencesService.setEnableHaptics(enabled);
  }

  Future<void> setTranslateTriviaToIndonesian(bool enabled) async {
    _translateTriviaToIndonesian = enabled;
    notifyListeners();
    await _preferencesService.setTranslateTriviaToIndonesian(enabled);
  }

  Future<void> markSyncedNow() async {
    final now = DateTime.now();
    _lastSyncedAt = now;
    notifyListeners();
    await _preferencesService.setLastSyncedAt(now);
  }
}
