import 'dart:convert';

import '../models/learning_record.dart';
import '../models/writing_models.dart';
import 'api_transport.dart';
import 'api_transport_stub.dart'
    if (dart.library.io) 'api_transport_io.dart';

/// HTTP client connecting Grammora to the Node.js + SQLite backend API.
class GrammoraApiClient {
  GrammoraApiClient({
    this.baseUrl = const String.fromEnvironment(
      'GRAMMORA_API_URL',
      defaultValue: 'http://127.0.0.1:8081',
    ),
    ApiTransport? transport,
  }) : _transport = transport ?? createDefaultTransport();

  final String baseUrl;
  final ApiTransport _transport;
  String? _bearerToken;

  String? get bearerToken => _bearerToken;

  void setToken(String? token) {
    _bearerToken = token;
  }

  Map<String, String> _headers() => {
        'Content-Type': 'application/json',
        if (_bearerToken != null && _bearerToken!.isNotEmpty)
          'Authorization': 'Bearer $_bearerToken',
      };

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final res = await _transport.send(
      method: method,
      url: '$baseUrl$path',
      headers: _headers(),
      body: body == null ? null : jsonEncode(body),
    );
    final decoded = res.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw ApiException(
        statusCode: res.statusCode,
        message: (decoded['error'] as String?) ?? 'Request failed',
      );
    }
    return decoded;
  }

  Future<Map<String, dynamic>> checkHealth() => _request('GET', '/api/health');

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final data = await _request(
      'POST',
      '/api/auth/register',
      body: {'name': name, 'email': email, 'password': password},
    );
    _bearerToken = data['token'] as String?;
    return data;
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final data = await _request(
      'POST',
      '/api/auth/login',
      body: {'email': email, 'password': password},
    );
    _bearerToken = data['token'] as String?;
    return data;
  }

  Future<void> logout() async {
    if (_bearerToken == null) return;
    try {
      await _request('POST', '/api/auth/logout');
    } finally {
      _bearerToken = null;
    }
  }

  Future<void> pushDecision(LearningDecision decision) async {
    if (_bearerToken == null) return;
    await _request('POST', '/api/decisions', body: decision.toJson());
  }

  Future<void> toggleDecisionBookmark(String decisionId) async {
    if (_bearerToken == null) return;
    await _request('PATCH', '/api/decisions/$decisionId/bookmark');
  }

  Future<void> pushQuizResult(QuizResult result) async {
    if (_bearerToken == null) return;
    await _request('POST', '/api/quizzes/results', body: result.toJson());
  }

  Future<void> toggleVocabularyBookmark(String wordId) async {
    if (_bearerToken == null) return;
    await _request('PUT', '/api/vocabulary/saved/$wordId');
  }

  Future<void> pushWritingEntry(WritingEntry entry) async {
    if (_bearerToken == null) return;
    await _request('POST', '/api/writing/entries', body: entry.toJson());
  }

  Future<void> updatePreferences({int? dailyGoal, String? themeMode}) async {
    if (_bearerToken == null) return;
    await _request(
      'PATCH',
      '/api/preferences',
      body: {
        if (dailyGoal != null) 'dailyGoal': dailyGoal,
        if (themeMode != null) 'themeMode': themeMode,
      },
    );
  }

  Future<Map<String, dynamic>> fetchProgress() =>
      _request('GET', '/api/progress');
}

class ApiException implements Exception {
  const ApiException({
    required this.statusCode,
    required this.message,
  });

  final int statusCode;
  final String message;

  @override
  String toString() => 'ApiException($statusCode): $message';
}
