import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nano_core/nano_core.dart';

class MockUserSession extends NanoEntity<String> {
  const MockUserSession({required super.id});

  @override
  List<Object?> get props => [id];
}

class FakeAuthRepository extends NanoAuthRepository<MockUserSession> {
  FakeAuthRepository({required super.storage});

  bool sessionCleared = false;

  @override
  void clearSession() {
    super.clearSession();
    sessionCleared = true;
  }
}

class FakeStorage extends NanoStorage {
  final Map<String, dynamic> _map = {};

  @override
  T? get<T>(String key) => _map[key] as T?;

  @override
  void set<T>(String key, T value) => _map[key] = value;

  @override
  void delete(String key) => _map.remove(key);

  @override
  void clear({String? prefix}) => _map.clear();

  @override
  bool has(String key) => _map.containsKey(key);
}

/// Repository whose renewal result, failure and timing are controlled by tests.
class RenewingAuthRepository extends NanoAuthRepository<MockUserSession> {
  RenewingAuthRepository({
    required super.client,
    required super.storage,
    this.renewResult = true,
    this.renewError,
  });

  final bool renewResult;
  final Object? renewError;
  Completer<void>? gate;
  int refreshCalls = 0;
  int clearCalls = 0;

  @override
  Future<bool> refreshSession() async {
    refreshCalls++;
    await gate?.future;
    if (renewError != null) throw renewError!;
    if (renewResult) saveToken('new-jwt');
    return renewResult;
  }

  @override
  void clearSession() {
    super.clearSession();
    clearCalls++;
  }
}

/// Repository that renews through the same client, like a real app.
class HttpRenewingAuthRepository extends RenewingAuthRepository {
  HttpRenewingAuthRepository({required super.client, required super.storage});

  @override
  Future<bool> refreshSession() async {
    refreshCalls++;
    await client.post<void>('/auth/refresh');
    saveToken('new-jwt');
    return true;
  }
}

/// Repository that clears the session itself before renewing.
class SelfClearingAuthRepository extends RenewingAuthRepository {
  SelfClearingAuthRepository({
    required super.client,
    required super.storage,
    super.renewResult,
  });

  @override
  Future<bool> refreshSession() {
    clearSession();
    return super.refreshSession();
  }
}

/// Client that runs the interceptor like a real driver and answers 401 to the
/// first [unauthorizedResponses] requests.
class FakeHttpClient extends NanoHttpClient {
  FakeHttpClient();

  late NanoAuthInterceptor interceptor;
  final List<NanoHttpRequest> sent = [];
  int unauthorizedResponses = 0;

  Future<NanoHttpResponse<T>> _send<T>(
    String method,
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    final request = await interceptor.onRequest(
      NanoHttpRequest(
        method: method,
        url: path,
        headers: {...?headers},
        queryParameters: {...?queryParameters},
        body: data,
      ),
    );
    sent.add(request);
    if (unauthorizedResponses > 0) {
      unauthorizedResponses--;
      final error = NanoHttpError(
        message: 'Unauthorized',
        statusCode: NanoHttpCode.unauthorized,
        request: request,
      );
      final recovery = await interceptor.onError(error);
      if (recovery == null) throw error;
      return NanoHttpResponse<T>(
        data: recovery.data as T?,
        statusCode: recovery.statusCode,
        request: request,
      );
    }
    return NanoHttpResponse<T>(statusCode: 200, request: request);
  }

  @override
  Future<NanoHttpResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) => _send('GET', path, queryParameters: queryParameters, headers: headers);

  @override
  Future<NanoHttpResponse<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) => _send(
    'POST',
    path,
    data: data,
    queryParameters: queryParameters,
    headers: headers,
  );

  @override
  Future<NanoHttpResponse<T>> put<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) => _send(
    'PUT',
    path,
    data: data,
    queryParameters: queryParameters,
    headers: headers,
  );

  @override
  Future<NanoHttpResponse<T>> delete<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) => _send(
    'DELETE',
    path,
    data: data,
    queryParameters: queryParameters,
    headers: headers,
  );

  @override
  Future<NanoHttpResponse<T>> patch<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) => _send(
    'PATCH',
    path,
    data: data,
    queryParameters: queryParameters,
    headers: headers,
  );
}

void main() {
  group('NanoAuthInterceptor', () {
    late FakeStorage storage;
    late FakeAuthRepository authRepo;

    setUp(() {
      storage = FakeStorage();
      authRepo = FakeAuthRepository(storage: storage);
    });

    tearDown(() async {
      await GetIt.I.reset();
    });

    test('injects Bearer token into outgoing requests', () async {
      authRepo.saveToken('jwt-12345');

      final interceptor = NanoAuthInterceptor(authRepository: authRepo);

      const request = NanoHttpRequest(
        url: '/profile',
        method: 'GET',
      );

      final modified = await interceptor.onRequest(request);
      expect(modified.headers['Authorization'], 'Bearer jwt-12345');
    });

    test('bypasses excluded paths', () async {
      authRepo.saveToken('jwt-12345');

      final interceptor = NanoAuthInterceptor(
        authRepository: authRepo,
        excludePaths: ['/public/login'],
      );

      const request = NanoHttpRequest(
        url: '/public/login',
        method: 'POST',
      );

      final modified = await interceptor.onRequest(request);
      expect(modified.headers.containsKey('Authorization'), isFalse);
    });

    test(
      'clears session and triggers onUnauthorized callback on 401 error',
      () async {
        authRepo.saveToken('jwt-12345');
        var unauthorizedCalled = false;

        final interceptor = NanoAuthInterceptor(
          authRepository: authRepo,
          onUnauthorized: () => unauthorizedCalled = true,
        );

        const error = NanoHttpError(message: 'Unauthorized', statusCode: 401);

        final recovery = interceptor.onError(error);
        expect(recovery, isNull);
        expect(authRepo.sessionCleared, isTrue);
        expect(unauthorizedCalled, isTrue);
      },
    );

    test(
      'resolves concrete repository subtype lazily via authRepositoryProvider '
      'for both token injection and 401 session cleanup without GetIt',
      () async {
        late FakeAuthRepository lateWiredRepo;
        var unauthorizedCalled = false;

        final interceptor = NanoAuthInterceptor(
          authRepositoryProvider: () => lateWiredRepo,
          onUnauthorized: () => unauthorizedCalled = true,
        );

        lateWiredRepo = FakeAuthRepository(storage: storage)
          ..saveToken('lazy-jwt-999');

        const request = NanoHttpRequest(
          url: '/orders',
          method: 'GET',
        );
        final modified = await interceptor.onRequest(request);
        expect(modified.headers['Authorization'], 'Bearer lazy-jwt-999');

        const error = NanoHttpError(
          message: 'Unauthorized',
          statusCode: NanoHttpCode.unauthorized,
        );
        await interceptor.onError(error);
        expect(lateWiredRepo.sessionCleared, isTrue);
        expect(lateWiredRepo.isAuthenticated, isFalse);
        expect(unauthorizedCalled, isTrue);
      },
    );

    test('a 401 without renewal empties the cache registered in GetIt', () {
      final cache = NanoMemoryCache()..set('/orders', 'statement of user A');
      GetIt.I.registerSingleton<NanoCache>(cache);
      authRepo.saveToken('jwt-12345');

      NanoAuthInterceptor(authRepository: authRepo).onError(
        const NanoHttpError(
          message: 'Unauthorized',
          statusCode: NanoHttpCode.unauthorized,
        ),
      );

      expect(cache.get<String>('/orders'), isNull);
    });

    test('warns once when no repository is found', () async {
      final warnings = <String>[];
      NanoLogger.init(enabled: true, customPrinter: warnings.add);
      addTearDown(NanoLogger.reset);
      const interceptor = NanoAuthInterceptor(excludePaths: ['/login']);

      await interceptor.onRequest(
        const NanoHttpRequest(url: '/login', method: 'POST'),
      );
      expect(warnings, isEmpty);

      for (final url in ['/orders', '/profile']) {
        await interceptor.onRequest(NanoHttpRequest(url: url, method: 'GET'));
      }
      expect(warnings.single, contains('No NanoAuthRepository found'));
    });
  });

  group('NanoAuthInterceptor refreshOnUnauthorized', () {
    late FakeHttpClient client;
    late int unauthorizedCount;

    setUp(() {
      client = FakeHttpClient();
      unauthorizedCount = 0;
    });

    RenewingAuthRepository wire({
      bool refreshOnUnauthorized = true,
      bool renewResult = true,
      Object? renewError,
      List<String> excludePaths = const [],
    }) {
      final repository = RenewingAuthRepository(
        client: client,
        storage: FakeStorage(),
        renewResult: renewResult,
        renewError: renewError,
      )..saveToken('old-jwt');
      client.interceptor = NanoAuthInterceptor(
        authRepository: repository,
        refreshOnUnauthorized: refreshOnUnauthorized,
        excludePaths: excludePaths,
        onUnauthorized: () => unauthorizedCount++,
      );
      return repository;
    }

    test('disabled: a 401 clears the session without renewing', () async {
      final repository = wire(refreshOnUnauthorized: false);
      client.unauthorizedResponses = 1;

      await expectLater(
        client.get<void>('/subscriptions'),
        throwsA(isA<NanoHttpError>()),
      );
      expect(repository.refreshCalls, 0);
      expect(repository.clearCalls, 1);
      expect(unauthorizedCount, 1);
      expect(client.sent, hasLength(1));
    });

    test(
      'renewal succeeds: resends the same request with the new token',
      () async {
        final repository = wire();
        client.unauthorizedResponses = 1;

        final response = await client.post<void>(
          '/subscriptions',
          data: {'plan': 'annual'},
          queryParameters: {'coupon': 'WELCOME'},
        );

        expect(response.statusCode, 200);
        expect(repository.refreshCalls, 1);
        expect(repository.clearCalls, 0);
        expect(unauthorizedCount, 0);
        expect(client.sent, hasLength(2));
        final first = client.sent.first;
        final retried = client.sent.last;
        expect(first.headers['Authorization'], 'Bearer old-jwt');
        expect(retried.headers['Authorization'], 'Bearer new-jwt');
        expect(retried.method, 'POST');
        expect(retried.url, first.url);
        expect(retried.body, first.body);
        expect(retried.queryParameters, first.queryParameters);
      },
    );

    test('renewal fails or throws: clears the session', () async {
      for (final failing in [
        () => wire(renewResult: false),
        () => wire(renewError: StateError('refresh endpoint down')),
      ]) {
        unauthorizedCount = 0;
        final repository = failing();
        client
          ..sent.clear()
          ..unauthorizedResponses = 1;

        await expectLater(
          client.get<void>('/subscriptions'),
          throwsA(isA<NanoHttpError>()),
        );
        expect(repository.refreshCalls, 1);
        expect(repository.clearCalls, 1);
        expect(unauthorizedCount, 1);
        expect(client.sent, hasLength(1));
      }
    });

    test('concurrent 401s share a single renewal', () async {
      final repository = wire()..gate = Completer<void>();
      client.unauthorizedResponses = 3;

      final calls = [
        client.get<void>('/subscriptions'),
        client.get<void>('/plans'),
        client.get<void>('/benefits'),
      ];
      await pumpEventQueue();
      repository.gate!.complete();
      final responses = await Future.wait(calls);

      expect(repository.refreshCalls, 1);
      expect(responses.map((r) => r.statusCode), everyElement(200));
      expect(client.sent, hasLength(6));
    });

    test(
      'a retried request that gets 401 again is not renewed twice',
      () async {
        final repository = wire();
        client.unauthorizedResponses = 2;

        await expectLater(
          client.get<void>('/subscriptions'),
          throwsA(isA<NanoHttpError>()),
        );
        expect(repository.refreshCalls, 1);
        expect(repository.clearCalls, 1);
        expect(unauthorizedCount, 1);
        expect(client.sent, hasLength(2));
      },
    );

    test('a 401 on an excluded path never triggers a renewal', () async {
      final repository = wire(excludePaths: ['/auth/refresh']);
      client.unauthorizedResponses = 1;

      await expectLater(
        client.post<void>('/auth/refresh'),
        throwsA(isA<NanoHttpError>()),
      );
      expect(repository.refreshCalls, 0);
      expect(repository.clearCalls, 1);
      expect(unauthorizedCount, 1);
    });

    group('when the refresh endpoint is missing from excludePaths', () {
      late HttpRenewingAuthRepository repository;

      setUp(() {
        repository = HttpRenewingAuthRepository(
          client: client,
          storage: FakeStorage(),
        )..saveToken('old-jwt');
        client.interceptor = NanoAuthInterceptor(
          authRepository: repository,
          refreshOnUnauthorized: true,
          onUnauthorized: () => unauthorizedCount++,
        );
      });

      Future<void> failRenewal() async {
        client.unauthorizedResponses = 2;
        await expectLater(
          client.get<void>('/orders').timeout(const Duration(seconds: 2)),
          throwsA(isA<NanoHttpError>()),
        );
      }

      test('a 401 on it ends the request with the error', () async {
        await failRenewal();

        expect(repository.refreshCalls, 1);
        expect(repository.isAuthenticated, isFalse);
      });

      test('a 401 on it expires the session only once', () async {
        await failRenewal();

        expect(repository.clearCalls, 1);
        expect(unauthorizedCount, 1);
      });

      test('a new login renews again after the failure', () async {
        await failRenewal();
        repository.saveToken('old-jwt');
        client.unauthorizedResponses = 1;

        final response = await client.get<void>('/orders');

        expect(response.statusCode, 200);
        expect(repository.refreshCalls, 2);
        expect(client.sent.last.headers['Authorization'], 'Bearer new-jwt');
      });
    });
  });

  group('NanoAuthInterceptor onUnauthorized with concurrent 401s', () {
    late FakeHttpClient client;
    late int unauthorizedCount;

    setUp(() {
      client = FakeHttpClient();
      unauthorizedCount = 0;
    });

    RenewingAuthRepository wire({
      bool refreshOnUnauthorized = false,
      String? Function()? tokenProvider,
    }) {
      final repository = RenewingAuthRepository(
        client: client,
        storage: FakeStorage(),
        renewResult: false,
      );
      client.interceptor = NanoAuthInterceptor(
        authRepository: repository,
        tokenProvider: tokenProvider,
        refreshOnUnauthorized: refreshOnUnauthorized,
        onUnauthorized: () => unauthorizedCount++,
      );
      return repository;
    }

    Future<void> failThreeRequests({Map<String, String>? headers}) {
      client.unauthorizedResponses = 3;
      return Future.wait([
        for (final path in ['/subscriptions', '/plans', '/benefits'])
          expectLater(
            client.get<void>(path, headers: headers),
            throwsA(isA<NanoHttpError>()),
          ),
      ]);
    }

    test('without renewal it runs once', () async {
      final repository = wire()..saveToken('jwt');

      await failThreeRequests();

      expect(unauthorizedCount, 1);
      expect(repository.isAuthenticated, isFalse);
    });

    test('when the shared renewal fails it runs once', () async {
      final repository = wire(refreshOnUnauthorized: true)..saveToken('jwt');

      await failThreeRequests();

      expect(repository.refreshCalls, 1);
      expect(unauthorizedCount, 1);
      expect(repository.isAuthenticated, isFalse);
    });

    test('it runs again when the session of a new login expires', () async {
      final repository = wire()..saveToken('jwt');
      await failThreeRequests();

      repository.saveToken('jwt');
      await failThreeRequests();

      expect(unauthorizedCount, 2);
    });

    test('requests in flight during a logout never call it', () async {
      final repository = wire()..saveToken('jwt');

      final requests = failThreeRequests();
      await repository.logout();
      await requests;

      expect(client.sent, hasLength(3));
      expect(unauthorizedCount, 0);
    });

    test('a token kept outside the repository calls it on every 401', () async {
      wire(tokenProvider: () => 'external-jwt');

      await failThreeRequests();

      expect(unauthorizedCount, 3);
    });

    test(
      'an authorization header set by the app calls it on every 401',
      () async {
        wire();

        await failThreeRequests(headers: {'Authorization': 'Bearer app-jwt'});

        expect(unauthorizedCount, 3);
      },
    );
  });

  group('NanoAuthInterceptor 401 from an ended session', () {
    late FakeHttpClient client;
    late int unauthorizedCount;

    setUp(() {
      client = FakeHttpClient();
      unauthorizedCount = 0;
    });

    RenewingAuthRepository wire({
      bool refreshOnUnauthorized = true,
      RenewingAuthRepository? repository,
    }) {
      final wired =
          repository ??
          RenewingAuthRepository(client: client, storage: FakeStorage());
      client.interceptor = NanoAuthInterceptor(
        authRepository: wired,
        refreshOnUnauthorized: refreshOnUnauthorized,
        onUnauthorized: () => unauthorizedCount++,
      );
      return wired..saveToken('old-jwt');
    }

    /// Sends a request with the current session and returns its 401, which the
    /// test delivers later through `onError`.
    Future<NanoHttpError> sendSlowRequest() async => NanoHttpError(
      message: 'Unauthorized',
      statusCode: NanoHttpCode.unauthorized,
      request: await client.interceptor.onRequest(
        const NanoHttpRequest(method: 'POST', url: '/orders'),
      ),
    );

    test('without renewal it keeps the session of the next login', () async {
      final repository = wire(refreshOnUnauthorized: false);
      final lateError = await sendSlowRequest();
      await repository.logout();
      repository.saveToken('next-user-jwt');

      await client.interceptor.onError(lateError);

      expect(repository.token, 'next-user-jwt');
      expect(unauthorizedCount, 0);
    });

    test('with renewal it never resends with the next user token', () async {
      final repository = wire();
      final lateError = await sendSlowRequest();
      await repository.logout();
      repository.saveToken('next-user-jwt');

      final recovery = await client.interceptor.onError(lateError);

      expect(recovery, isNull);
      expect(client.sent, isEmpty);
      expect(repository.refreshCalls, 0);
      expect(repository.token, 'next-user-jwt');
      expect(unauthorizedCount, 0);
    });

    test('a late 401 of the same renewed session is still resent', () async {
      wire();
      final lateError = await sendSlowRequest();
      client.unauthorizedResponses = 1;
      await client.get<void>('/plans');

      final recovery = await client.interceptor.onError(lateError);

      expect(recovery?.statusCode, 200);
      expect(client.sent.last.url, '/orders');
      expect(client.sent.last.headers['Authorization'], 'Bearer new-jwt');
      expect(unauthorizedCount, 0);
    });

    test('a logout during the renewal stays logged out', () async {
      final repository = wire()..gate = Completer<void>();
      client.unauthorizedResponses = 1;

      final request = expectLater(
        client.post<void>('/orders'),
        throwsA(isA<NanoHttpError>()),
      );
      await pumpEventQueue();
      await repository.logout();
      repository.gate!.complete();
      await request;

      expect(repository.refreshCalls, 1);
      expect(repository.isAuthenticated, isFalse);
      expect(client.sent, hasLength(1));
      expect(unauthorizedCount, 0);
    });

    test('a refreshSession that clears and fails calls back once', () async {
      final repository = wire(
        repository: SelfClearingAuthRepository(
          client: client,
          storage: FakeStorage(),
          renewResult: false,
        ),
      );
      client.unauthorizedResponses = 3;

      await Future.wait([
        for (final path in ['/subscriptions', '/plans', '/benefits'])
          expectLater(client.get<void>(path), throwsA(isA<NanoHttpError>())),
      ]);

      expect(repository.isAuthenticated, isFalse);
      expect(unauthorizedCount, 1);
    });

    test('a refreshSession that clears and renews resends', () async {
      final repository = wire(
        repository: SelfClearingAuthRepository(
          client: client,
          storage: FakeStorage(),
        ),
      );
      client.unauthorizedResponses = 3;

      final responses = await Future.wait([
        for (final path in ['/subscriptions', '/plans', '/benefits'])
          client.get<void>(path),
      ]);

      expect(responses.map((r) => r.statusCode), everyElement(200));
      expect(repository.token, 'new-jwt');
      expect(unauthorizedCount, 0);
    });
  });

  group('NanoAuthInterceptor allowedHosts', () {
    late FakeAuthRepository authRepo;
    late int unauthorizedCount;

    setUp(() {
      authRepo = FakeAuthRepository(storage: FakeStorage())..saveToken('jwt');
      unauthorizedCount = 0;
    });

    NanoAuthInterceptor build({List<String> allowedHosts = const []}) =>
        NanoAuthInterceptor(
          authRepository: authRepo,
          allowedHosts: allowedHosts,
          onUnauthorized: () => unauthorizedCount++,
        );

    Future<bool> receivesToken(
      String url, {
      List<String> allowedHosts = const ['api.example.com'],
    }) async {
      final request = await build(
        allowedHosts: allowedHosts,
      ).onRequest(NanoHttpRequest(method: 'GET', url: url));
      return request.headers.containsKey('Authorization');
    }

    NanoHttpError unauthorizedFrom(String url) => NanoHttpError(
      message: 'Unauthorized',
      statusCode: NanoHttpCode.unauthorized,
      request: NanoHttpRequest(method: 'GET', url: url),
    );

    test('a listed host receives the token', () async {
      expect(await receivesToken('https://api.example.com/me'), isTrue);
    });

    test('a host outside the list does not receive the token', () async {
      expect(await receivesToken('https://cdn.other.com/a.png'), isFalse);
      expect(await receivesToken('//cdn.other.com/a.png'), isFalse);
    });

    test('a lookalike host does not receive the token', () async {
      expect(await receivesToken('https://api.example.com.evil.com/'), isFalse);
      expect(await receivesToken('https://api.example.com@evil.com/'), isFalse);
    });

    test('a relative path receives the token', () async {
      expect(await receivesToken('/me'), isTrue);
    });

    test('a 401 from a host outside the list keeps the session', () {
      final interceptor = build(allowedHosts: ['api.example.com'])
        ..onError(unauthorizedFrom('https://cdn.other.com/a.png'));
      expect(authRepo.isAuthenticated, isTrue);
      expect(unauthorizedCount, 0);

      interceptor.onError(unauthorizedFrom('https://api.example.com/me'));
      expect(authRepo.isAuthenticated, isFalse);
      expect(unauthorizedCount, 1);
    });

    test('a 401 from a host outside the list never renews', () async {
      final interceptor = NanoAuthInterceptor(
        authRepository: authRepo,
        refreshOnUnauthorized: true,
        onUnauthorized: () => unauthorizedCount++,
      );

      await interceptor.onError(unauthorizedFrom('https://cdn.other.com/'));
      expect(authRepo.isAuthenticated, isTrue);
      expect(unauthorizedCount, 0);
    });

    test('the console names each host without the token once', () async {
      final messages = <String>[];
      NanoLogger.init(
        enabled: true,
        filter: const NanoLogFilter.all(),
        customPrinter: messages.add,
      );
      addTearDown(NanoLogger.reset);

      await receivesToken('https://first.example.org/a');
      await receivesToken('https://first.example.org/b');
      await receivesToken('https://second.example.org/');

      final told = messages.where((text) => text.contains('allowedHosts'));
      expect(told, hasLength(2));
      expect(told.join(), isNot(contains('jwt')));
    });

    test('without the option no full address receives the token', () async {
      const url = 'https://cdn.other.com/a.png';
      expect(await receivesToken(url, allowedHosts: const []), isFalse);
      expect(await receivesToken('/me', allowedHosts: const []), isTrue);

      await build().onError(unauthorizedFrom(url));
      expect(authRepo.isAuthenticated, isTrue);
      expect(unauthorizedCount, 0);
    });
  });
}
