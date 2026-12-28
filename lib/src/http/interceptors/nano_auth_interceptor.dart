import 'dart:async';
import 'package:get_it/get_it.dart';
import '../../logger/nano_logger.dart';
import '../../repository/internal/nano_auth_session_counter.dart';
import '../../repository/nano_auth_repository.dart';
import '../nano_http_client.dart';
import '../nano_http_code.dart';
import '../nano_http_error.dart';
import '../nano_http_request.dart';
import '../nano_http_response.dart';
import 'nano_http_interceptor.dart';

/// An HTTP interceptor that automatically injects Bearer/Authorization tokens
/// into outgoing requests and handles 401 Unauthorized responses.
///
/// Delegates token resolution directly to [NanoAuthRepository] as the single
/// source of truth.
class NanoAuthInterceptor implements NanoHttpInterceptor {
  /// Creates a [NanoAuthInterceptor] instance.
  ///
  /// Prefer injecting [authRepository] directly or passing
  /// [authRepositoryProvider] when breaking a circular construction dependency
  /// between `NanoHttpClient` and `NanoAuthRepository` in DI modules.
  /// If omitted, falls back to [GetIt] when registered under
  /// `NanoAuthRepository<dynamic>`.
  const NanoAuthInterceptor({
    this.headerPrefix = 'Bearer',
    this.headerName = 'Authorization',
    this.tokenProvider,
    this.onUnauthorized,
    this.excludePaths = const [],
    this.allowedHosts,
    NanoAuthRepository<dynamic>? authRepository,
    this.authRepositoryProvider,
    this.refreshOnUnauthorized = false,
  }) : _authRepository = authRepository;

  /// Prefix prepended to the token in the header (defaults to 'Bearer').
  final String headerPrefix;

  /// Header name (defaults to 'Authorization').
  final String headerName;

  /// Custom token resolver callback. If omitted, uses
  /// [NanoAuthRepository.token].
  final FutureOr<String?> Function()? tokenProvider;

  /// Callback executed when an HTTP 401 Unauthorized status is received.
  /// When the token lives in [NanoAuthRepository], concurrent 401s call it only
  /// once per session.
  final void Function()? onUnauthorized;

  /// URL path substrings to exclude from token injection and from
  /// [refreshOnUnauthorized] (e.g. login and the token refresh endpoint).
  final List<String> excludePaths;

  /// Hosts that may receive the token in absolute URLs (e.g.
  /// `['api.example.com']`). Relative paths always receive it.
  ///
  /// When `null` (default), every absolute URL receives the token, third
  /// parties included: set it when the same client also calls other hosts. A
  /// 401 from a host outside the list neither renews nor clears the session.
  final List<String>? allowedHosts;

  /// When `true`, a 401 calls [NanoAuthRepository.refreshSession] once and,
  /// if it returns `true`, sends the failed request again with the new token.
  /// Requests matching [excludePaths] never trigger a renewal. If the renewal
  /// fails, or the retried request gets another 401, the session is cleared
  /// and [onUnauthorized] runs, exactly as when this is `false` (default).
  final bool refreshOnUnauthorized;

  /// Lazy resolver for the active [NanoAuthRepository], allowing concrete
  /// repository subtypes (e.g. `() => i<AuthRepository>()`) to be wired
  /// without circular constructor dependencies or generic `GetIt` type misses.
  final NanoAuthRepository<dynamic>? Function()? authRepositoryProvider;

  final NanoAuthRepository<dynamic>? _authRepository;

  NanoAuthRepository<dynamic>? get _activeAuthRepository =>
      _authRepository ??
      authRepositoryProvider?.call() ??
      (GetIt.I.isRegistered<NanoAuthRepository<dynamic>>()
          ? GetIt.I<NanoAuthRepository<dynamic>>()
          : null);

  @override
  FutureOr<NanoHttpRequest> onRequest(NanoHttpRequest request) async {
    if (!_isAllowedHost(request.url)) return request;
    for (final excluded in excludePaths) {
      if (request.url.contains(excluded)) return request;
    }

    final repository = _activeAuthRepository;
    if (repository == null && tokenProvider == null) _warnNoRepository();
    final sessionToken = repository?.token;
    final session = repository == null || sessionToken == null
        ? null
        : NanoAuthSessionCounter.endedBy(repository);
    final token = tokenProvider != null ? await tokenProvider!() : sessionToken;

    if (token != null && token.isNotEmpty) {
      final updatedHeaders = Map<String, dynamic>.from(request.headers);
      updatedHeaders[headerName] = headerPrefix.isNotEmpty
          ? '$headerPrefix $token'
          : token;
      return request.copyWith(
        headers: updatedHeaders,
        extra: {...request.extra, _sessionKey: session},
      );
    }

    return request;
  }

  @override
  FutureOr<NanoHttpResponse<T>> onResponse<T>(NanoHttpResponse<T> response) =>
      response;

  @override
  FutureOr<NanoHttpResponse<dynamic>?> onError(NanoHttpError error) {
    if (error.statusCode != NanoHttpCode.unauthorized) return null;
    // A 401 raised by the renewal itself must fail it, never wait for it.
    if (NanoAuthSessionCounter.isRenewing) return null;
    final repository = _activeAuthRepository;
    final request = error.request;
    if (request != null && !_isAllowedHost(request.url)) return null;
    // That session is already over: nothing to renew, clear or report.
    if (_sessionEnded(repository, request)) return null;
    final canRenew =
        refreshOnUnauthorized &&
        repository != null &&
        request != null &&
        _resendable.contains(request.method.toUpperCase()) &&
        Zone.current[_retryZoneKey] != true &&
        !excludePaths.any(request.url.contains);
    if (canRenew) return _renewAndResend(repository, request);
    _expireSession(repository);
    return null;
  }

  static const _sessionKey = 'nanoAuthSession';
  static const _resendable = {'GET', 'POST', 'PUT', 'PATCH', 'DELETE'};
  static const Symbol _retryZoneKey = #nanoAuthRetry;
  static final Expando<Future<bool>> _renewals = Expando('nano_auth_renewal');

  static final Expando<bool> _warned = Expando('nano_auth_no_repository');

  /// Every request goes out without a token in this case: say it once.
  void _warnNoRepository() {
    if (_warned[this] == true) return;
    _warned[this] = true;
    NanoLogger.warning(
      'No NanoAuthRepository found: requests are sent without a token. Pass '
      'authRepository or authRepositoryProvider to NanoAuthInterceptor, or '
      'register the repository in GetIt as NanoAuthRepository<dynamic>.',
      tag: 'NanoAuthInterceptor',
    );
  }

  bool _isAllowedHost(String url) {
    final hosts = allowedHosts;
    if (hosts == null) return true;
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    final isRelative = !uri.hasScheme && !uri.hasAuthority;
    return isRelative || hosts.contains(uri.host);
  }

  /// Whether the session [request] was sent with has ended since then.
  bool _sessionEnded(
    NanoAuthRepository<dynamic>? repository,
    NanoHttpRequest? request,
  ) {
    final session = request?.extra[_sessionKey];
    return repository != null &&
        session != null &&
        session != NanoAuthSessionCounter.endedBy(repository);
  }

  void _expireSession(NanoAuthRepository<dynamic>? repository) {
    repository?.clearSession();
    onUnauthorized?.call();
  }

  Future<NanoHttpResponse<dynamic>?> _renewAndResend(
    NanoAuthRepository<dynamic> repository,
    NanoHttpRequest request,
  ) async {
    final renewed = await _renewOnce(repository);
    if (_sessionEnded(repository, request)) {
      // Signed out during the renewal: drop the token it has just saved.
      if (renewed) repository.clearSession();
      return null;
    }
    if (renewed) {
      return runZoned(
        () => _resend(repository.client, request),
        zoneValues: {_retryZoneKey: true},
      );
    }
    _expireSession(repository);
    return null;
  }

  /// Shares one in-flight renewal among concurrent 401s.
  Future<bool> _renewOnce(NanoAuthRepository<dynamic> repository) =>
      _renewals[repository] ??= NanoAuthSessionCounter.renew(repository)
          .catchError((Object _) => false)
          .whenComplete(() => _renewals[repository] = null);

  /// Sends [request] again without the old authorization header; [onRequest]
  /// adds the new token.
  Future<NanoHttpResponse<dynamic>> _resend(
    NanoHttpClient client,
    NanoHttpRequest request,
  ) {
    final headers = {
      for (final MapEntry(:key, :value) in request.headers.entries)
        if (key != headerName) key: '$value',
    };
    final url = request.url;
    final query = request.queryParameters;
    final body = request.body;
    return switch (request.method.toUpperCase()) {
      'POST' => client.post(
        url,
        data: body,
        queryParameters: query,
        headers: headers,
      ),
      'PUT' => client.put(
        url,
        data: body,
        queryParameters: query,
        headers: headers,
      ),
      'PATCH' => client.patch(
        url,
        data: body,
        queryParameters: query,
        headers: headers,
      ),
      'DELETE' => client.delete(
        url,
        data: body,
        queryParameters: query,
        headers: headers,
      ),
      _ => client.get(url, queryParameters: query, headers: headers),
    };
  }
}
