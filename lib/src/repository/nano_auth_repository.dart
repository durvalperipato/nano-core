import 'dart:async';

import 'package:flutter/foundation.dart' show internal, nonVirtual, protected;
import 'package:get_it/get_it.dart';

import '../cache/nano_cache.dart';
import '../equatable/nano_equatable.dart';
import '../http/nano_http_client.dart';
import '../storage/nano_storage.dart';

/// An abstract repository for handling user authentication, session
/// persistence, and token lifecycle management.
abstract class NanoAuthRepository<Session extends NanoEquatable> {
  /// Creates a [NanoAuthRepository] instance.
  ///
  /// Tokens are credentials: pass [storage] as a storage encrypted at rest.
  /// If [client] is omitted, it resolves from [GetIt].
  NanoAuthRepository({
    required this.storage,
    this.tokenStorageKey = defaultTokenStorageKey,
    this.refreshTokenStorageKey = defaultRefreshTokenStorageKey,
    NanoHttpClient? client,
  }) : _client = client;

  /// Default storage key for authentication access tokens.
  static const String defaultTokenStorageKey = 'auth.access_token';

  /// Default storage key for refresh tokens.
  static const String defaultRefreshTokenStorageKey = 'auth.refresh_token';

  // Marks the code that runs inside [renewSession].
  static const String _renewalTag = 'nano_auth_renewal';

  Session? _session;
  int _signOutCount = 0;
  Future<bool>? _renewal;

  final NanoHttpClient? _client;

  /// Key used to store/retrieve the authentication access token in [storage].
  final String tokenStorageKey;

  /// Key used to store/retrieve the refresh token in [storage].
  final String refreshTokenStorageKey;

  /// The HTTP client used to perform requests.
  NanoHttpClient get client => _client ?? GetIt.I<NanoHttpClient>();

  /// The storage of the access and refresh tokens.
  final NanoStorage storage;

  /// Retrieves the current stored access token.
  String? get token => storage.get<String>(tokenStorageKey);

  /// Retrieves the current stored refresh token.
  String? get refreshToken => storage.get<String>(refreshTokenStorageKey);

  /// Checks if a non-empty access token is present in [storage].
  bool get isAuthenticated => token != null && token!.isNotEmpty;

  /// The signed-in user, or `null` when nobody is signed in or the stored
  /// token was not checked yet. Kept in memory only.
  Session? get session => _session;

  /// Whether the user is signed in, ready for `NanoProtectedRoute.hasAccess`.
  ///
  /// `null` means that a token is stored, but [session] was not loaded yet.
  bool? get isSignedIn {
    if (!isAuthenticated) return false;
    if (session == null) return null;
    return true;
  }

  /// Saves the access token (and optionally [refreshToken]) to [storage].
  void saveToken(String token, {String? refreshToken}) {
    storage.set(tokenStorageKey, token);
    if (refreshToken != null && refreshToken.isNotEmpty) {
      storage.set(refreshTokenStorageKey, refreshToken);
    }
  }

  /// Clears [session], the access and refresh tokens from [storage] and
  /// empties the [NanoCache] registered in [GetIt], so responses cached for
  /// this user never reach the next one.
  ///
  /// A cache passed straight to a repository (not registered in [GetIt])
  /// must be cleared by the app on logout.
  void clearSession() {
    // A renewal only swaps the tokens: the user stays signed in.
    if (!isInsideRenewal) _endSession();
    storage.delete(tokenStorageKey);
    storage.delete(refreshTokenStorageKey);
    if (GetIt.I.isRegistered<NanoCache>()) GetIt.I<NanoCache>().clear();
  }

  void _endSession() {
    _signOutCount++;
    _session = null;
  }

  /// Refreshes the active session using the stored [refreshToken].
  ///
  /// Override it to call your backend's refresh endpoint and save the new
  /// tokens with [saveToken]; return `true` on success, or `false` to end the
  /// session. Do not catch the errors of the server: they tell a refused token
  /// from a server that is down. If yours answers 500 to an expired refresh
  /// token, catch that one and return `false`.
  ///
  /// This method defines HOW to renew and never runs on its own: call it
  /// yourself, or enable
  /// `NanoAuthInterceptor(refreshOnUnauthorized: true)` so a 401 triggers one
  /// renewal and retries the failed request.
  /// Pick one: with the interceptor enabled, never call it yourself, because
  /// only the interceptor joins concurrent renewals into a single call.
  /// Defaults to returning `false` (no renewal).
  Future<bool> refreshSession() async => false;

  /// How many times a user signed out or lost the session. A request keeps this
  /// number to tell, when the answer comes, whether its user is still there.
  @internal
  int get signOutCount => _signOutCount;

  /// Whether the current code runs inside [renewSession].
  @internal
  static bool get isInsideRenewal => Zone.current[_renewalTag] == true;

  /// Runs [refreshSession] once for every request waiting for a new token.
  @internal
  Future<bool> renewSession() => _renewal ??= runZoned(
    refreshSession,
    zoneValues: {_renewalTag: true},
  ).whenComplete(() => _renewal = null);

  /// Asks the server for the user of the stored token.
  ///
  /// Override it and never call it: [restoreSession] does, and keeps the
  /// answer in [session]. Defaults to returning `null`.
  @protected
  Future<Session?> fetchSession() async => null;

  /// Loads the user of the stored token and keeps it in [session].
  ///
  /// Call it when the app opens and after the [saveToken] of a login. An answer
  /// that arrives after the user signed out is dropped.
  @nonVirtual
  Future<Session?> restoreSession() async {
    if (!isAuthenticated) return null;
    final signOutsBefore = _signOutCount;
    final loaded = await fetchSession();
    final signedOutMeanwhile = _signOutCount != signOutsBefore;
    if (signedOutMeanwhile) return null;
    if (loaded != null) _session = loaded;
    return loaded;
  }

  /// Logs out the user and clears the current session.
  Future<void> logout() async => clearSession();
}
