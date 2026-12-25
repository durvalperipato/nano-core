import 'package:flutter_test/flutter_test.dart';
import 'package:nano_core/nano_core.dart';

class Order extends NanoEntity<String> {
  const Order({required super.id});

  @override
  List<Object?> get props => [id];
}

class OrderAdapter extends NanoAdapter<Order> {
  @override
  Order fromMap(Map<String, dynamic> map) => Order(id: map['id'] as String);

  @override
  Map<String, dynamic> toMap(Order entity) => {'id': entity.id};
}

class OrderRepository extends NanoRepository<Order, String> {
  OrderRepository({required super.client})
    : super(endpoint: '/orders', adapter: OrderAdapter());
}

/// Client that records the path of every request.
class RecordingHttpClient implements NanoHttpClient {
  final List<String> paths = [];

  NanoHttpResponse<T> _reply<T>(String path) {
    paths.add(path);
    return NanoHttpResponse<T>(data: {'id': '1'} as T, statusCode: 200);
  }

  @override
  Future<NanoHttpResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async => _reply(path);

  @override
  Future<NanoHttpResponse<T>> put<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async => _reply(path);

  @override
  Future<NanoHttpResponse<T>> delete<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async => _reply(path);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('NanoRepository id in the endpoint path', () {
    const id = '../../users/me?x=1';
    const encodedPath = '/orders/..%2F..%2Fusers%2Fme%3Fx%3D1';
    late RecordingHttpClient client;
    late OrderRepository repository;

    setUp(() {
      client = RecordingHttpClient();
      repository = OrderRepository(client: client);
    });

    test('getById encodes the id', () async {
      await repository.getById(id);
      expect(client.paths, [encodedPath]);
    });

    test('update encodes the id', () async {
      await repository.update(const Order(id: id));
      expect(client.paths, [encodedPath]);
    });

    test('delete encodes the id', () async {
      await repository.delete(id);
      expect(client.paths, [encodedPath]);
    });

    test('rejects "." and ".." without calling the API', () async {
      for (final dots in ['.', '..']) {
        await expectLater(repository.getById(dots), throwsArgumentError);
        await expectLater(
          repository.update(Order(id: dots)),
          throwsArgumentError,
        );
        await expectLater(repository.delete(dots), throwsArgumentError);
      }
      expect(client.paths, isEmpty);
    });

    test('keeps ordinary ids unchanged', () async {
      for (final ordinary in ['42', '3f2b-77_a.b']) {
        await repository.getById(ordinary);
        expect(client.paths.last, '/orders/$ordinary');
      }
    });
  });
}
