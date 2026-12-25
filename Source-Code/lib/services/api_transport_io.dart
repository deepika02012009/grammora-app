import 'dart:convert';
import 'dart:io';

import 'api_transport.dart';

/// Native `dart:io` HTTP transport for Android, iOS, desktop, and Dart VM tests.
ApiTransport createDefaultTransport() => _IoApiTransport();

class _IoApiTransport implements ApiTransport {
  final HttpClient _client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 3);

  @override
  Future<ApiResponse> send({
    required String method,
    required String url,
    required Map<String, String> headers,
    String? body,
  }) async {
    final request = await _client.openUrl(method, Uri.parse(url));
    headers.forEach((key, value) => request.headers.set(key, value));
    if (body != null) {
      request.write(body);
    }
    final response = await request.close();
    final responseBody = await utf8.decodeStream(response);
    return ApiResponse(statusCode: response.statusCode, body: responseBody);
  }
}
