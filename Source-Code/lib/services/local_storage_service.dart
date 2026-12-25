import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/learning_record.dart';
import '../models/user_account.dart';
import '../models/writing_models.dart';

/// Minimal key-value storage contract for offline persistence and testing.
abstract class StorageBackend {
  Future<String?> getString(String key);
  Future<void> setString(String key, String value);
  Future<int?> getInt(String key);
  Future<void> setInt(String key, int value);
  Future<void> remove(String key);
}

/// SharedPreferences-backed storage for Android, iOS, and Web.
class SharedPrefsStorageBackend implements StorageBackend {
  SharedPrefsStorageBackend(this._prefs);

  final SharedPreferences _prefs;

  @override
  Future<String?> getString(String key) async => _prefs.getString(key);

  @override
  Future<void> setString(String key, String value) async =>
      _prefs.setString(key, value);

  @override
  Future<int?> getInt(String key) async => _prefs.getInt(key);

  @override
  Future<void> setInt(String key, int value) async => _prefs.setInt(key, value);

  @override
  Future<void> remove(String key) async => _prefs.remove(key);
}

/// Lightweight in-memory storage backend for deterministic unit and widget tests.
class InMemoryStorageBackend implements StorageBackend {
  final Map<String, Object> _store = {};

  @override
  Future<String?> getString(String key) async => _store[key] as String?;

  @override
  Future<void> setString(String key, String value) async {
    _store[key] = value;
  }

  @override
  Future<int?> getInt(String key) async => _store[key] as int?;

  @override
  Future<void> setInt(String key, int value) async {
    _store[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _store.remove(key);
  }
}

/// Persists Grammora accounts, sessions, and per-user learning progress offline.
class LocalStorageService {
  LocalStorageService(this._backend);

  static const _decisionsKey = 'grammora_decisions_v1';
  static const _themeModeKey = 'grammora_theme_mode_v1';
  static const _dailyGoalKey = 'grammora_daily_goal_v1';
  static const _accountsKey = 'grammora_accounts_v2';
  static const _sessionKey = 'grammora_auth_session_v1';
  static const _savedVocabKey = 'grammora_saved_vocab_v1';
  static const _quizResultsKey = 'grammora_quiz_results_v1';
  static const _writingEntriesKey = 'grammora_writing_entries_v1';
  static const _dailyChallengeKey = 'grammora_daily_challenge_v1';

  final StorageBackend _backend;

  static Future<LocalStorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return LocalStorageService(SharedPrefsStorageBackend(prefs));
  }

  String _scoped(String baseKey, String userId) => '${baseKey}_$userId';

  Future<List<LearningDecision>> loadDecisions({
    String userId = 'guest',
  }) async {
    final raw = await _backend.getString(_scoped(_decisionsKey, userId));
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((entry) => LearningDecision.fromJson(entry as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveDecisions(
    List<LearningDecision> decisions, {
    String userId = 'guest',
  }) async {
    final payload = jsonEncode(decisions.map((item) => item.toJson()).toList());
    await _backend.setString(_scoped(_decisionsKey, userId), payload);
  }

  Future<List<UserAccount>> loadAccounts() async {
    final raw = await _backend.getString(_accountsKey);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((entry) => UserAccount.fromJson(entry as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveAccounts(List<UserAccount> accounts) async {
    final payload = jsonEncode(accounts.map((item) => item.toJson()).toList());
    await _backend.setString(_accountsKey, payload);
  }

  Future<AuthSession?> loadSession() async {
    final raw = await _backend.getString(_sessionKey);
    if (raw == null || raw.isEmpty) return null;
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return AuthSession.fromJson(decoded);
  }

  Future<void> saveSession(AuthSession? session) async {
    if (session == null) {
      await _backend.remove(_sessionKey);
    } else {
      await _backend.setString(_sessionKey, jsonEncode(session.toJson()));
    }
  }

  Future<Set<String>> loadSavedVocabularyIds({
    String userId = 'guest',
  }) async {
    final raw = await _backend.getString(_scoped(_savedVocabKey, userId));
    if (raw == null || raw.isEmpty) return {};
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.map((entry) => entry.toString()).toSet();
  }

  Future<void> saveSavedVocabularyIds(
    Set<String> ids, {
    String userId = 'guest',
  }) async {
    await _backend.setString(
      _scoped(_savedVocabKey, userId),
      jsonEncode(ids.toList()),
    );
  }

  Future<List<QuizResult>> loadQuizResults({
    String userId = 'guest',
  }) async {
    final raw = await _backend.getString(_scoped(_quizResultsKey, userId));
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((entry) => QuizResult.fromJson(entry as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveQuizResults(
    List<QuizResult> results, {
    String userId = 'guest',
  }) async {
    final payload = jsonEncode(results.map((item) => item.toJson()).toList());
    await _backend.setString(_scoped(_quizResultsKey, userId), payload);
  }

  Future<List<WritingEntry>> loadWritingEntries({
    String userId = 'guest',
  }) async {
    final raw = await _backend.getString(_scoped(_writingEntriesKey, userId));
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((entry) => WritingEntry.fromJson(entry as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveWritingEntries(
    List<WritingEntry> entries, {
    String userId = 'guest',
  }) async {
    final payload = jsonEncode(entries.map((item) => item.toJson()).toList());
    await _backend.setString(_scoped(_writingEntriesKey, userId), payload);
  }

  Future<DailyChallengeProgress?> loadDailyChallengeProgress({
    String userId = 'guest',
  }) async {
    final raw = await _backend.getString(_scoped(_dailyChallengeKey, userId));
    if (raw == null || raw.isEmpty) return null;
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return DailyChallengeProgress.fromJson(decoded);
  }

  Future<void> saveDailyChallengeProgress(
    DailyChallengeProgress progress, {
    String userId = 'guest',
  }) async {
    await _backend.setString(
      _scoped(_dailyChallengeKey, userId),
      jsonEncode(progress.toJson()),
    );
  }

  Future<AppPreferences> loadPreferences({
    String userId = 'guest',
  }) async {
    final themeName = await _backend.getString(_themeModeKey);
    final goal = await _backend.getInt(_scoped(_dailyGoalKey, userId));
    final themeMode = ThemeMode.values.firstWhere(
      (mode) => mode.name == themeName,
      orElse: () => ThemeMode.light,
    );
    return AppPreferences(
      themeMode: themeMode,
      dailyGoal: goal ?? 5,
    );
  }

  Future<void> savePreferences(
    AppPreferences preferences, {
    String userId = 'guest',
  }) async {
    await _backend.setString(_themeModeKey, preferences.themeMode.name);
    await _backend.setInt(_scoped(_dailyGoalKey, userId), preferences.dailyGoal);
  }
}
