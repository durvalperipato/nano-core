import 'package:get_it/get_it.dart';

import '../cache/nano_cache.dart';
import '../entity/nano_entity.dart';
import '../http/nano_http_client.dart';
import '../logger/nano_logger.dart';
import '../storage/nano_storage.dart';
import 'internal/nano_auth_session_counter.dart';

/// An abstract repository for handling user authentication, session
/// persistence, and token lifecycle management.
abstract class NanoAuthRepository<Session extends NanoEntity<dynamic>> {
  /// Creates a [NanoAuthRepository] instance.
  ///
  /// If [client] is omitted, it resolves from [GetIt]. Pass [storage] as a
  /// storage encrypted at rest: tokens are credentials. Omitting it falls back
  /// to the general [NanoStorage] in [GetIt], which is deprecated.
  const NanoAuthRepository({
    this.tokenStorageKey = defaultTokenStorageKey,
    this.refreshTokenStorageKey = defaultRefreshTokenStorageKey,
    NanoHttpClient? client,
    NanoStorage? storage,
  }) : _client = client,
       _storage = storage;

  /// Default storage key for authentication access tokens.
  static const String defaultTokenStorageKey = 'auth.access_token';

  /// Default storage key for refresh tokens.
  static const String defaultRefreshTokenStorageKey = 'auth.refresh_token';

  final NanoHttpClient? _client;
  final NanoStorage? _storage;

  /// Key used to store/retrieve the authentication access token in [storage].
  final String tokenStorageKey;

  /// Key used to store/retrieve the refresh token in [storage].
  final String refreshTokenStorageKey;

  /// The HTTP client used to perform requests.
  NanoHttpClient get client => _client ?? GetIt.I<NanoHttpClient>();

  /// The active storage for the access and refresh tokens.
  ///
  /// Tokens are credentials: inject a storage encrypted at rest via the
  /// constructor (`super.storage`). Falling back to the general [NanoStorage]
  /// registered in [GetIt] is deprecated and will be removed in 2.0.0.
  // TODO(cleanup): Remove the GetIt fallback in version 2.0.0
  NanoStorage? get storage =>
      _storage ??
      (GetIt.I.isRegistered<NanoStorage>() ? GetIt.I<NanoStorage>() : null);

  /// Retrieves the current stored access token.
  String? get token => storage?.get<String>(tokenStorageKey);

  /// Retrieves the current stored refresh token.
  String? get refreshToken => storage?.get<String>(refreshTokenStorageKey);

  /// Checks if a non-empty access token is present in [storage].
  bool get isAuthenticated => token != null && token!.isNotEmpty;

  /// Saves the access token (and optionally [refreshToken]) to [storage].
  ///
  /// Throws a [StateError] if [storage] was neither injected via constructor
  /// nor registered in [GetIt]. Logs a warning when the tokens fall back to
  /// the general [NanoStorage] (deprecated).
  void saveToken(String token, {String? refreshToken}) {
    final activeStorage = storage;
    if (activeStorage == null) {
      throw StateError(
        'Cannot save auth token in $runtimeType: NanoStorage was neither '
        'injected via constructor nor registered in GetIt.',
      );
    }
    // TODO(cleanup): Remove in version 2.0.0 with the GetIt storage fallback
    if (_storage == null) {
      NanoLogger.warning(
        'Auth tokens are being saved in the general NanoStorage. Inject a '
        'storage encrypted at rest via the constructor (super.storage) and '
        'delete "$tokenStorageKey" and "$refreshTokenStorageKey" from the '
        'general storage: users sign in again and get fresh tokens. This '
        'fallback is deprecated and will be removed in 2.0.0.',
        tag: 'NanoAuthRepository',
      );
    }
    activeStorage.set(tokenStorageKey, token);
    if (refreshToken != null && refreshToken.isNotEmpty) {
      activeStorage.set(refreshTokenStorageKey, refreshToken);
    }
  }

  /// Clears stored authentication and refresh tokens from [storage] and
  /// empties the [NanoCache] registered in [GetIt], so responses cached for
  /// this user never reach the next one.
  ///
  /// A cache passed straight to a repository (not registered in [GetIt])
  /// must be cleared by the app on logout.
  void clearSession() {
    NanoAuthSessionCounter.end(this);
    storage?.delete(tokenStorageKey);
    storage?.delete(refreshTokenStorageKey);
    if (GetIt.I.isRegistered<NanoCache>()) GetIt.I<NanoCache>().clear();
  }

  /// Refreshes the active session using the stored [refreshToken].
  ///
  /// Override it to call your backend's refresh endpoint and save the new
  /// tokens with [saveToken]; return `true` on success. This method defines
  /// HOW to renew and never runs on its own: call it yourself, or enable
  /// `NanoAuthInterceptor(refreshOnUnauthorized: true)` so a 401 triggers one
  /// renewal and retries the failed request.
  /// Pick one: with the interceptor enabled, never call it yourself, because
  /// only the interceptor joins concurrent renewals into a single call.
  /// Defaults to returning `false` (no renewal).
  Future<bool> refreshSession() async => false;

  /// Restores and validates the current active user session.
  ///
  /// Subclasses can optionally override this method to perform profile
  /// retrieval or validation. Defaults to returning `null`.
  Future<Session?> restoreSession() async => null;

  /// Logs out the user and clears the current session.
  Future<void> logout() async => clearSession();
}
