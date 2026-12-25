import 'api_transport.dart';

/// Fallback no-op transport used when `dart:io` is unavailable (e.g. Web).
ApiTransport createDefaultTransport() => _StubApiTransport();

class _StubApiTransport implements ApiTransport {
  @override
  Future<ApiResponse> send({
    required String method,
    required String url,
    required Map<String, String> headers,
    String? body,
  }) {
    throw UnsupportedError('Remote HTTP transport is unavailable on this target.');
  }
}
