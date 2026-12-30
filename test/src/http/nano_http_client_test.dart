import 'package:flutter_test/flutter_test.dart';
import 'package:nano_core/nano_core.dart';

class _User extends NanoEntity<String> {
  const _User({required super.id});

  @override
  List<Object?> get props => [id];
}

class _MemoryStorage extends NanoStorage {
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

class _RenewingRepository extends NanoAuthRepository<_User> {
  _RenewingRepository({required super.client, required super.storage});

  @override
  Future<bool> refreshSession() async {
    saveToken('new-jwt');
    return true;
  }
}

/// Client that only writes its transport, like a real driver.
class _TransportClient extends NanoHttpClient {
  _TransportClient({super.interceptors});

  final List<NanoHttpRequest> sent = [];

  /// Tokens the fake server answers with a 401.
  final Set<String> expiredTokens = {};

  /// When set, every call fails with this status code.
  int? failure;

  @override
  Future<NanoHttpResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) => runInterceptors<T>(
    NanoHttpRequest(method: 'GET', url: path, headers: {...?headers}),
    (request) async {
      sent.add(request);
      final status = expiredTokens.contains(request.headers['Authorization'])
          ? NanoHttpCode.unauthorized
          : failure;
      if (status != null) {
        throw NanoHttpError(message: 'Failed', statusCode: status);
      }
      return NanoHttpResponse<T>(statusCode: 200, request: request);
    },
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _RecordingInterceptor implements NanoHttpInterceptor {
  _RecordingInterceptor(this.name, this.calls);

  final String name;
  final List<String> calls;
  NanoHttpError? error;

  @override
  NanoHttpRequest onRequest(NanoHttpRequest request) {
    calls.add('$name request');
    return request;
  }

  @override
  NanoHttpResponse<T> onResponse<T>(NanoHttpResponse<T> response) {
    calls.add('$name response');
    return response;
  }

  @override
  NanoHttpResponse<dynamic>? onError(NanoHttpError error) {
    calls.add('$name error');
    this.error = error;
    return null;
  }
}

void main() {
  group('NanoHttpClient interceptors', () {
    late List<String> calls;

    setUp(() => calls = []);

    test('addInterceptor runs it after the ones of the constructor', () async {
      final client = _TransportClient(
        interceptors: [_RecordingInterceptor('first', calls)],
      )..addInterceptor(_RecordingInterceptor('added', calls));

      await client.get<void>('/orders');

      expect(calls, [
        'first request',
        'added request',
        'first response',
        'added response',
      ]);
    });

    test('addInterceptor does not affect other clients', () async {
      _TransportClient().addInterceptor(_RecordingInterceptor('added', calls));

      await _TransportClient().get<void>('/orders');

      expect(calls, isEmpty);
    });

    test('a failure reaches onError with the request that was sent', () async {
      final interceptor = _RecordingInterceptor('only', calls);
      final client = _TransportClient(interceptors: [interceptor])
        ..failure = 500;

      await expectLater(
        client.get<void>('/orders'),
        throwsA(
          isA<NanoHttpError>().having((e) => e.statusCode, 'statusCode', 500),
        ),
      );

      expect(calls, ['only request', 'only error']);
      expect(interceptor.error?.request, same(client.sent.single));
    });

    test('a 401 renews the token and resends the request', () async {
      final client = _TransportClient()..expiredTokens.add('Bearer old-jwt');
      final repository = _RenewingRepository(
        client: client,
        storage: _MemoryStorage(),
      )..saveToken('old-jwt');
      client.addInterceptor(
        NanoAuthInterceptor(
          authRepository: repository,
          refreshOnUnauthorized: true,
        ),
      );

      final response = await client.get<void>('/orders');

      expect(response.statusCode, 200);
      expect(client.sent.map((r) => r.headers['Authorization']), [
        'Bearer old-jwt',
        'Bearer new-jwt',
      ]);
    });
  });
}
