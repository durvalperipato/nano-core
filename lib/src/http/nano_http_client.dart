import 'package:flutter/foundation.dart' show protected;

import 'interceptors/nano_http_interceptor.dart';
import 'nano_http_error.dart';
import 'nano_http_request.dart';
import 'nano_http_response.dart';

/// An abstract interface defining the standard contract for HTTP clients.
///
/// This allows swapping out the underlying HTTP implementation
/// (e.g., Dio, Http) without affecting the rest of the application.
abstract class NanoHttpClient {
  /// Creates a [NanoHttpClient] instance with optional initial [interceptors].
  const NanoHttpClient({this.interceptors = const []});

  /// The list of registered HTTP interceptors.
  final List<NanoHttpInterceptor> interceptors;

  static final Expando<List<NanoHttpInterceptor>> _added = Expando(
    'nano_http_added_interceptors',
  );

  /// Registers an interceptor to the client pipeline, after [interceptors].
  void addInterceptor(NanoHttpInterceptor interceptor) =>
      (_added[this] ??= []).add(interceptor);

  /// Sends [request] through all interceptors. Call it in every HTTP method:
  /// a client that skips it sends no token and logs nothing.
  ///
  /// [transport] performs the call and throws a [NanoHttpError] on failure, so
  /// an interceptor can recover from it (e.g. renew the token after a 401).
  @protected
  Future<NanoHttpResponse<T>> runInterceptors<T>(
    NanoHttpRequest request,
    Future<NanoHttpResponse<T>> Function(NanoHttpRequest request) transport,
  ) async {
    final pipeline = [...interceptors, ...?_added[this]];
    var sent = request;
    for (final interceptor in pipeline) {
      sent = await interceptor.onRequest(sent);
    }

    NanoHttpResponse<T> response;
    try {
      response = await transport(sent);
    } on NanoHttpError catch (e, stackTrace) {
      final error = e.request != null
          ? e
          : NanoHttpError(
              message: e.message,
              statusCode: e.statusCode,
              request: sent,
              response: e.response,
              error: e.error,
              stackTrace: e.stackTrace,
            );
      for (final interceptor in pipeline) {
        final recovered = await interceptor.onError(error);
        if (recovered != null) {
          return NanoHttpResponse<T>(
            data: recovered.data as T?,
            statusCode: recovered.statusCode,
            statusMessage: recovered.statusMessage,
            headers: recovered.headers,
            request: sent,
          );
        }
      }
      Error.throwWithStackTrace(error, stackTrace);
    }

    for (final interceptor in pipeline) {
      response = await interceptor.onResponse<T>(response);
    }
    return response;
  }

  /// Sends an HTTP GET request.
  Future<NanoHttpResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  });

  /// Sends an HTTP POST request.
  Future<NanoHttpResponse<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  });

  /// Sends an HTTP PUT request.
  Future<NanoHttpResponse<T>> put<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  });

  /// Sends an HTTP DELETE request.
  Future<NanoHttpResponse<T>> delete<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  });

  /// Sends an HTTP PATCH request.
  Future<NanoHttpResponse<T>> patch<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  });
}
