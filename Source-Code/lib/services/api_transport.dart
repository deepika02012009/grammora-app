/// Minimal HTTP response wrapper returned by [ApiTransport].
class ApiResponse {
  const ApiResponse({
    required this.statusCode,
    required this.body,
  });

  final int statusCode;
  final String body;
}

/// Platform-neutral HTTP transport contract for [GrammoraApiClient].
abstract class ApiTransport {
  Future<ApiResponse> send({
    required String method,
    required String url,
    required Map<String, String> headers,
    String? body,
  });
}
