import 'package:flutter_test/flutter_test.dart';
import 'package:nano_core/nano_core.dart';

void main() {
  group('NanoHttpLogInterceptor', () {
    late List<String> output;
    late List<NanoLogEntry> errors;

    setUp(() {
      output = [];
      errors = [];
      NanoLogger.init(
        enabled: true,
        showColors: false,
        customPrinter: output.add,
        onError: errors.add,
      );
    });

    tearDown(NanoLogger.reset);

    void logExchange(
      NanoHttpLogInterceptor interceptor, {
      required Object body,
    }) {
      final request = NanoHttpRequest(
        method: 'POST',
        url: '/login',
        body: body,
      );
      final response = NanoHttpResponse<dynamic>(
        data: body,
        statusCode: 200,
        request: request,
      );
      interceptor
        ..onRequest(request)
        ..onResponse(response)
        ..onError(
          NanoHttpError(
            message: 'Server error',
            statusCode: 500,
            request: request,
            response: response,
          ),
        );
    }

    test('does not log request, response or error bodies by default', () {
      logExchange(const NanoHttpLogInterceptor(), body: {'name': 'ana'});

      expect(output, hasLength(3));
      expect(output.join(), isNot(contains('ana')));
      expect(errors.single.data, isNull);
    });

    test('logBody masks credentials inside maps and lists', () {
      logExchange(
        const NanoHttpLogInterceptor(logBody: true),
        body: {
          'name': 'ana',
          'password': 'S3CR3T-1',
          'user': {'refreshToken': 'S3CR3T-2'},
          'clients': [
            {'client_secret': 'S3CR3T-3'},
          ],
        },
      );

      expect(output, everyElement(contains('ana')));
      expect(output.join(), isNot(contains('S3CR3T')));
      expect('${errors.single.data}', isNot(contains('S3CR3T')));
    });

    test('masks credentials in headers and query parameters', () {
      const NanoHttpLogInterceptor(logHeaders: true).onRequest(
        const NanoHttpRequest(
          method: 'GET',
          url: '/orders',
          headers: {
            'Authorization': 'Bearer S3CR3T-1',
            'X-Api-Key': 'S3CR3T-2',
            'Accept': 'application/json',
          },
          queryParameters: {'access_token': 'S3CR3T-3', 'page': 2},
        ),
      );

      expect(output.single, isNot(contains('S3CR3T')));
      expect(output.single, contains('application/json'));
      expect(output.single, contains('page: 2'));
    });

    test('masks credentials in the URL query', () {
      const NanoHttpLogInterceptor().onRequest(
        const NanoHttpRequest(
          method: 'GET',
          url: '/orders?token=S3CR3T&page=2',
        ),
      );

      expect(output.single, contains('/orders?token=***&page=2'));
    });
  });
}
