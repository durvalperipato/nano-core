import '../../logger/nano_logger.dart';
import '../nano_http_error.dart';
import '../nano_http_request.dart';
import '../nano_http_response.dart';
import 'nano_http_interceptor.dart';

/// An out-of-the-box HTTP interceptor that formats and logs network requests,
/// responses, and errors using [NanoLogger].
///
/// Values of sensitive keys (passwords, tokens, secrets, cookies, API keys)
/// are masked in headers, query parameters, URLs, and in maps and lists of
/// the body. Bodies of other types, such as a raw JSON string, are not.
class NanoHttpLogInterceptor implements NanoHttpInterceptor {
  /// Creates a [NanoHttpLogInterceptor] instance.
  const NanoHttpLogInterceptor({
    this.logRequest = true,
    this.logResponse = true,
    this.logError = true,
    this.logHeaders = false,
    this.logBody = false,
    this.tag = 'NanoHttp',
  });

  /// Whether to log outgoing requests.
  final bool logRequest;

  /// Whether to log incoming responses.
  final bool logResponse;

  /// Whether to log errors and exceptions.
  final bool logError;

  /// Whether to log request/response headers.
  final bool logHeaders;

  /// Whether to log request, response, and error bodies. Defaults to `false`:
  /// bodies may hold personal data that masking does not know about.
  final bool logBody;

  /// Log tag prefix.
  final String tag;

  static const String _mask = '***';
  static final RegExp _sensitiveKey = RegExp(
    'password|token|secret|authorization|cookie|code_?verifier|api[-_]?key',
    caseSensitive: false,
  );
  static final RegExp _queryEntry = RegExp('([?&]([^=&#]+)=)[^&#]*');

  static Object? _redact(Object? value) => switch (value) {
    final Map<dynamic, dynamic> map => {
      for (final MapEntry(:key, :value) in map.entries)
        key: _sensitiveKey.hasMatch('$key') ? _mask : _redact(value),
    },
    final List<dynamic> list => [for (final item in list) _redact(item)],
    _ => value,
  };

  static String _redactUrl(String url) => url.replaceAllMapped(
    _queryEntry,
    (m) => _sensitiveKey.hasMatch(m[2]!) ? '${m[1]}$_mask' : m[0]!,
  );

  @override
  NanoHttpRequest onRequest(NanoHttpRequest request) {
    if (logRequest) {
      final details = <String, dynamic>{};
      if (logHeaders && request.headers.isNotEmpty) {
        details['headers'] = _redact(request.headers);
      }
      if (request.queryParameters.isNotEmpty) {
        details['queryParams'] = _redact(request.queryParameters);
      }
      if (logBody && request.body != null) {
        details['body'] = _redact(request.body);
      }

      NanoLogger.http(
        _redactUrl(request.url),
        httpMethod: request.method,
        tag: tag,
        method: 'onRequest',
        data: details.isNotEmpty ? details : null,
      );
    }
    return request;
  }

  @override
  NanoHttpResponse<T> onResponse<T>(NanoHttpResponse<T> response) {
    if (logResponse) {
      NanoLogger.http(
        'HTTP Response [${response.data.runtimeType}]',
        httpMethod: response.request?.method,
        statusCode: response.statusCode,
        tag: tag,
        method: 'onResponse',
        data: logBody ? _redact(response.data) : null,
      );
    }
    return response;
  }

  @override
  NanoHttpResponse<dynamic>? onError(NanoHttpError error) {
    if (logError) {
      NanoLogger.error(
        error.message,
        httpMethod: error.request?.method,
        statusCode: error.statusCode,
        tag: tag,
        method: 'onError',
        data: logBody ? _redact(error.response?.data) : null,
        error: error.error,
        stackTrace: error.stackTrace,
      );
    }
    return null;
  }
}
