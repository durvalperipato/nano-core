import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nano_core/nano_core.dart';

class _User extends NanoUserSession {
  const _User(this.id);

  final String id;

  @override
  List<Object?> get props => [...super.props, id];
}

class _MemoryStorage extends NanoStorage {
  final Map<String, dynamic> _data = {};

  @override
  T? get<T>(String key) => _data[key] as T?;

  @override
  void set<T>(String key, T value) => _data[key] = value;

  @override
  void delete(String key) => _data.remove(key);

  @override
  void clear({String? prefix}) => _data.clear();

  @override
  bool has(String key) => _data.containsKey(key);
}

/// Server that only accepts the token `new` and renews it at `/token`.
class _Server extends NanoHttpClient {
  _Server({super.interceptors});

  int renewals = 0;

  /// Thrown by `/token`. When `null`, the renewal works.
  Object? renewalError;

  /// Holds the answer of `/token` until it completes.
  Future<void> renewalDelay = Future.value();

  @override
  Future<NanoHttpResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) => runInterceptors<T>(
    NanoHttpRequest(method: 'GET', url: path, headers: {...?headers}),
    (request) async {
      if (path == '/token') {
        renewals++;
        await renewalDelay;
        if (renewalError case final error?) throw error;
      } else if (request.headers['Authorization'] != 'Bearer new') {
        throw const NanoHttpError(message: 'Expired', statusCode: 401);
      }
      return NanoHttpResponse<T>(statusCode: 200, request: request);
    },
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _AuthRepository extends NanoAuthRepository<_User> {
  _AuthRepository({required super.storage, super.client});

  bool clearsBeforeRenewing = false;

  @override
  Future<bool> refreshSession() async {
    if (clearsBeforeRenewing) clearSession();
    await client.get<void>('/token');
    saveToken('new');
    return true;
  }

  @override
  Future<_User?> fetchSession() async {
    await client.get<void>('/users/me');
    return const _User('1');
  }
}

void main() {
  group('NanoAuthInterceptor when the renewal fails', () {
    late _Server server;
    late _AuthRepository repository;
    late int unauthorizedCount;

    setUp(() {
      unauthorizedCount = 0;
      server = _Server(
        interceptors: [
          NanoAuthInterceptor(
            authRepositoryProvider: () => repository,
            refreshOnUnauthorized: true,
            excludePaths: const ['/token'],
            onUnauthorized: () => unauthorizedCount++,
          ),
        ],
      );
      repository = _AuthRepository(storage: _MemoryStorage(), client: server)
        ..saveToken('old');
    });

    NanoHttpError failure(int? statusCode) =>
        NanoHttpError(message: 'Renewal failed', statusCode: statusCode);

    Matcher throwsStatus(int? statusCode) => throwsA(
      isA<NanoHttpError>().having(
        (error) => error.statusCode,
        'statusCode',
        statusCode,
      ),
    );

    for (final statusCode in [500, 502, 503, 504, 408, 429, null]) {
      test(
        '$statusCode keeps the user signed in and reaches the page',
        () async {
          server.renewalError = failure(statusCode);
          await expectLater(
            server.get<void>('/orders'),
            throwsStatus(statusCode),
          );
          expect(repository.token, 'old');
          expect(unauthorizedCount, 0);

          server.renewalError = null;
          await expectLater(server.get<void>('/orders'), completes);
          expect(repository.token, 'new');
        },
      );
    }

    for (final statusCode in [400, 401, 403, 404]) {
      test('$statusCode ends the session once', () async {
        server.renewalError = failure(statusCode);

        await expectLater(server.get<void>('/orders'), throwsStatus(401));
        expect(repository.isAuthenticated, isFalse);
        expect(unauthorizedCount, 1);
      });
    }

    test('requests waiting together share the renewal and its error', () async {
      server.renewalError = failure(500);

      await Future.wait([
        for (final path in ['/orders', '/plans', '/benefits'])
          expectLater(server.get<void>(path), throwsStatus(500)),
      ]);
      expect(server.renewals, 1);
      expect(repository.token, 'old');
      expect(unauthorizedCount, 0);
    });

    test('ends the session when the token was already erased', () async {
      repository.clearsBeforeRenewing = true;
      server.renewalError = failure(500);

      await expectLater(server.get<void>('/orders'), throwsStatus(401));
      expect(repository.isSignedIn, isFalse);
      expect(unauthorizedCount, 1);
    });

    test('restoreSession works again when the server is back', () async {
      server.renewalError = failure(503);
      await expectLater(repository.restoreSession(), throwsStatus(503));
      expect(repository.isSignedIn, isNull);

      server.renewalError = null;
      expect(await repository.restoreSession(), const _User('1'));
      expect(repository.isSignedIn, isTrue);
    });

    test('a sign-out during the renewal stays signed out', () async {
      final delay = Completer<void>();
      server
        ..renewalDelay = delay.future
        ..renewalError = failure(500);
      final request = expectLater(
        server.get<void>('/orders'),
        throwsStatus(401),
      );
      await pumpEventQueue();
      repository.clearSession();
      delay.complete();

      await request;
      expect(repository.isAuthenticated, isFalse);
      expect(unauthorizedCount, 0);
    });
  });
}
