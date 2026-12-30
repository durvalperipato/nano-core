import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nano_core/nano_core.dart';

class MockAnalyticsObserver implements NanoAnalyticsObserver {
  final List<String> screens = [];
  final List<Map<String, dynamic>?> screenParameters = [];
  final List<String> events = [];
  final List<Map<String, dynamic>?> eventParameters = [];
  String? userId;
  final Map<String, String> properties = {};

  @override
  void onScreenView(String screenName, {Map<String, dynamic>? parameters}) {
    screens.add(screenName);
    screenParameters.add(parameters);
  }

  @override
  void onEvent(String name, {Map<String, dynamic>? parameters}) {
    events.add(name);
    eventParameters.add(parameters);
  }

  @override
  void setUserId(String? id) {
    userId = id;
  }

  @override
  void setUserProperty(String key, String value) {
    properties[key] = value;
  }
}

class MockCrashObserver implements NanoCrashObserver {
  final List<dynamic> errors = [];
  final List<StackTrace?> stackTraces = [];
  final List<dynamic> reasons = [];
  final List<bool> fatalFlags = [];
  final List<String> breadcrumbs = [];
  final Map<String, Object> customKeys = {};
  String? userId;

  @override
  void recordError(
    dynamic error,
    StackTrace? stackTrace, {
    dynamic reason,
    bool fatal = false,
  }) {
    errors.add(error);
    stackTraces.add(stackTrace);
    reasons.add(reason);
    fatalFlags.add(fatal);
  }

  @override
  void log(String message) {
    breadcrumbs.add(message);
  }

  @override
  void setCustomKey(String key, Object value) {
    customKeys[key] = value;
  }

  @override
  void setUserId(String? id) {
    userId = id;
  }
}

class ThrowingObserver implements NanoAnalyticsObserver, NanoCrashObserver {
  @override
  void onScreenView(String screenName, {Map<String, dynamic>? parameters}) {
    throw Exception('Crash in analytics');
  }

  @override
  void onEvent(String name, {Map<String, dynamic>? parameters}) {
    throw Exception('Crash in analytics event');
  }

  @override
  void recordError(
    dynamic error,
    StackTrace? stackTrace, {
    dynamic reason,
    bool fatal = false,
  }) {
    throw Exception('Crash in crash observer');
  }

  @override
  void log(String message) {
    throw Exception('Crash in log');
  }

  @override
  void setCustomKey(String key, Object value) {
    throw Exception('Crash in setCustomKey');
  }

  @override
  void setUserId(String? id) {
    throw Exception('Crash in setUserId');
  }

  @override
  void setUserProperty(String key, String value) {
    throw Exception('Crash in setUserProperty');
  }
}

void main() {
  setUp(() {
    NanoTelemetry.reset();
    NanoLogger.enabled = false;
    GetIt.I.reset();
  });

  tearDown(() {
    NanoTelemetry.reset();
    GetIt.I.reset();
  });

  group('NanoTelemetry Core & Observers', () {
    test('dispatches screen views and events to analytics observers', () {
      final obs1 = MockAnalyticsObserver();
      final obs2 = MockAnalyticsObserver();

      NanoTelemetry.init(analyticsObservers: [obs1, obs2]);

      NanoTelemetry.onScreenView('/home', parameters: {'origin': 'deeplink'});
      NanoTelemetry.onEvent('button_click', parameters: {'id': 'submit'});

      expect(obs1.screens, ['/home']);
      expect(obs1.screenParameters, [
        {'origin': 'deeplink'},
      ]);
      expect(obs1.events, ['button_click']);
      expect(obs1.eventParameters, [
        {'id': 'submit'},
      ]);

      expect(obs2.screens, ['/home']);
      expect(obs2.events, ['button_click']);
    });

    test(
      'dispatches error, breadcrumbs, and custom keys to crash observers',
      () {
        final crash1 = MockCrashObserver();
        final crash2 = MockCrashObserver();

        NanoTelemetry.init(crashObservers: [crash1, crash2]);

        final error = Exception('Simulated test failure');
        final stack = StackTrace.current;

        NanoTelemetry.recordError(
          error,
          stack,
          reason: 'Payment timeout',
          fatal: true,
          debugPrint: false,
        );

        NanoTelemetry.log('Navigated to checkout');
        NanoTelemetry.setCustomKey('tier', 'premium');

        expect(crash1.errors, [error]);
        expect(crash1.stackTraces, [stack]);
        expect(crash1.reasons, ['Payment timeout']);
        expect(crash1.fatalFlags, [true]);
        expect(crash1.breadcrumbs, ['Navigated to checkout']);
        expect(crash1.customKeys, {'tier': 'premium'});

        expect(crash2.errors, [error]);
        expect(crash2.breadcrumbs, ['Navigated to checkout']);
      },
    );

    test('synchronizes userId across both analytics and crash observers', () {
      final analytics = MockAnalyticsObserver();
      final crash = MockCrashObserver();

      NanoTelemetry.init(
        analyticsObservers: [analytics],
        crashObservers: [crash],
      );

      NanoTelemetry.setUserId('user_12345');
      expect(analytics.userId, 'user_12345');
      expect(crash.userId, 'user_12345');

      NanoTelemetry.setUserId(null);
      expect(analytics.userId, isNull);
      expect(crash.userId, isNull);
    });

    test('sets user property on analytics observers', () {
      final analytics = MockAnalyticsObserver();
      NanoTelemetry.init(analyticsObservers: [analytics]);

      NanoTelemetry.setUserProperty('plan', 'enterprise');
      expect(analytics.properties, {'plan': 'enterprise'});
    });

    test('respects master enabled switch', () {
      final analytics = MockAnalyticsObserver();
      final crash = MockCrashObserver();

      NanoTelemetry.init(
        analyticsObservers: [analytics],
        crashObservers: [crash],
        enabled: false,
      );

      NanoTelemetry.onScreenView('/home');
      NanoTelemetry.onEvent('tap');
      NanoTelemetry.recordError('err', null, debugPrint: false);
      NanoTelemetry.log('breadcrumb');

      expect(analytics.screens, isEmpty);
      expect(analytics.events, isEmpty);
      expect(crash.errors, isEmpty);
      expect(crash.breadcrumbs, isEmpty);
    });

    test('does not throw or break application if an observer fails', () {
      final throwing = ThrowingObserver();
      final normal = MockAnalyticsObserver();

      NanoTelemetry.init(analyticsObservers: [throwing, normal]);

      expect(() => NanoTelemetry.onScreenView('/test'), returnsNormally);
      expect(normal.screens, ['/test']);
    });

    test('can add and remove observers dynamically', () {
      final obs = MockAnalyticsObserver();
      final telemetry = NanoTelemetry()
        ..addAnalyticsObserver(obs)
        ..addAnalyticsObserver(obs);
      expect(telemetry.analyticsObservers.length, 1);

      telemetry.removeAnalyticsObserver(obs);
      expect(telemetry.analyticsObservers.length, 0);
    });
  });

  group('NanoDefaultInjections Telemetry Wiring', () {
    test('registers NanoTelemetry singleton when observers provided', () {
      final analytics = MockAnalyticsObserver();
      final crash = MockCrashObserver();

      NanoDefaultInjections.init(
        GetIt.I,
        analyticsObservers: [analytics],
        crashObservers: [crash],
      );

      expect(GetIt.I.isRegistered<NanoTelemetry>(), isTrue);
      final registered = GetIt.I<NanoTelemetry>();
      expect(registered.analyticsObservers, contains(analytics));
      expect(registered.crashObservers, contains(crash));
      expect(NanoTelemetry.instance, equals(registered));
    });
  });

  group('NanoRouteObserver Telemetry Integration', () {
    testWidgets('automatically tracks PageRoute screen views and breadcrumbs', (
      tester,
    ) async {
      final analytics = MockAnalyticsObserver();
      final crash = MockCrashObserver();
      NanoTelemetry.init(
        analyticsObservers: [analytics],
        crashObservers: [crash],
      );

      final observer = NanoRouteObserver();

      await tester.pumpWidget(
        MaterialApp(
          navigatorObservers: [observer],
          initialRoute: '/',
          routes: {
            '/': (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    '/details',
                    arguments: {'id': '42'},
                  );
                },
                child: const Text('Go to details'),
              ),
            ),
            '/details': (context) => const Scaffold(body: Text('Details')),
          },
        ),
      );

      expect(analytics.screens, contains('/'));
      expect(crash.breadcrumbs, contains('Navigation: push -> /'));

      await tester.tap(find.text('Go to details'));
      await tester.pumpAndSettle();

      expect(analytics.screens, contains('/details'));
      expect(analytics.screenParameters.last, {'id': '42'});
      expect(crash.breadcrumbs, contains('Navigation: push -> /details'));
    });

    testWidgets('trackArguments: false does not send arguments', (
      tester,
    ) async {
      final analytics = MockAnalyticsObserver();
      NanoTelemetry.init(analyticsObservers: [analytics]);
      final navigatorKey = GlobalKey<NavigatorState>();

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigatorKey,
          navigatorObservers: [NanoRouteObserver(trackArguments: false)],
          routes: {
            '/': (context) => const Text('Home'),
            '/details': (context) => const Text('Details'),
          },
        ),
      );
      navigatorKey.currentState?.pushNamed('/details', arguments: {'id': '42'});
      await tester.pumpAndSettle();

      expect(analytics.screens.last, '/details');
      expect(analytics.screenParameters.last, isNull);
    });

    group('with NanoApp and NanoRouter', () {
      late MockAnalyticsObserver analytics;
      late MockCrashObserver crash;

      Future<void> open(
        WidgetTester tester,
        String location, {
        Object? arguments,
      }) async {
        analytics = MockAnalyticsObserver();
        crash = MockCrashObserver();
        NanoTelemetry.init(
          analyticsObservers: [analytics],
          crashObservers: [crash],
        );
        Widget page(BuildContext context, NanoRouteArgs args) =>
            const Text('Page');
        await tester.pumpWidget(
          NanoApp(
            autoWireCrashHandlers: false,
            router: NanoRouter(
              routes: [
                NanoRoute(path: '/', builder: page),
                NanoRoute(path: '/reset-password', builder: page),
                NanoRoute(path: '/product/:id', builder: page),
                NanoRoute(path: '/pix/confirm', builder: page),
              ],
            ),
          ),
        );
        NanoRouter.navigatorKey.currentState?.pushNamed(
          location,
          arguments: arguments,
        );
        await tester.pumpAndSettle();
      }

      testWidgets('query and fragment are not sent', (tester) async {
        await open(tester, '/reset-password?token=S3CR3T#S3CR3T');

        expect(analytics.screens.last, '/reset-password');
        expect(crash.breadcrumbs.last, 'Navigation: push -> /reset-password');
      });

      testWidgets('a path value is sent as the route template', (tester) async {
        await open(tester, '/product/42');

        expect(analytics.screens.last, '/product/:id');
        expect(crash.breadcrumbs.last, 'Navigation: push -> /product/:id');
      });

      testWidgets('an unknown route is sent as /404', (tester) async {
        await open(tester, '/old/S3CR3T');

        expect(analytics.screens.last, '/404');
        expect(crash.breadcrumbs.last, 'Navigation: push -> /404');
      });

      testWidgets('the injected observer does not send arguments', (
        tester,
      ) async {
        await open(tester, '/pix/confirm', arguments: {'cpf': '12345678909'});

        expect(analytics.screens.last, '/pix/confirm');
        expect(analytics.screenParameters, everyElement(isNull));
      });
    });
  });

  group('NanoApp Global Error Handlers', () {
    test('setupGlobalErrorHandlers catches platform and framework errors', () {
      final crash = MockCrashObserver();
      NanoTelemetry.init(crashObservers: [crash]);

      NanoApp.resetGlobalErrorHandlersFlag();
      NanoApp.setupGlobalErrorHandlers();

      // Simulate Flutter framework error
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: Exception('Widget build failed'),
          stack: StackTrace.current,
          context: ErrorDescription('building MyWidget'),
        ),
      );

      expect(crash.errors, isNotEmpty);
      expect(crash.errors.first.toString(), contains('Widget build failed'));
      expect(crash.fatalFlags.first, isFalse);

      // Simulate PlatformDispatcher error
      PlatformDispatcher.instance.onError!(
        Exception('Async crash'),
        StackTrace.current,
      );

      expect(crash.errors.length, 2);
      expect(crash.errors.last.toString(), contains('Async crash'));
      expect(crash.fatalFlags.last, isTrue);
    });
  });

  group('NanoRepository Telemetry Integration', () {
    test(
      'reports parsing errors to recordError and network errors to log',
      () async {
        final crash = MockCrashObserver();
        NanoTelemetry.init(crashObservers: [crash]);

        final repo = _TestRepo(
          client: _MockHttpClient(shouldThrowOnNetwork: true),
          adapter: _TestAdapter(),
        );

        // 1. Network error triggers breadcrumb log only
        await expectLater(() => repo.getById('123'), throwsA(isA<Exception>()));

        expect(crash.breadcrumbs, isNotEmpty);
        expect(crash.breadcrumbs.first, contains('getById failed'));
        expect(crash.errors, isEmpty);

        // 2. Parsing error triggers recordError
        final parsingFailRepo = _TestRepo(
          client: _MockHttpClient(responseData: {'invalid': 'payload'}),
          adapter: _ThrowingAdapter(),
        );

        await expectLater(
          () => parsingFailRepo.getById('456'),
          throwsA(isA<FormatException>()),
        );

        expect(crash.errors, isNotEmpty);
        expect(crash.errors.first, isA<FormatException>());
        expect(
          crash.reasons.first.toString(),
          contains('Failed to parse _TestEntity'),
        );
      },
    );

    group('personal data', () {
      late MockCrashObserver crash;

      setUp(() {
        crash = MockCrashObserver();
        NanoTelemetry.init(crashObservers: [crash]);
      });

      test('getById breadcrumb has no id and no server text', () async {
        final repo = _TestRepo(
          client: _RejectingHttpClient(),
          adapter: _TestAdapter(),
        );

        await expectLater(
          repo.getById('12345678909'),
          throwsA(isA<NanoHttpError>()),
        );

        expect(crash.breadcrumbs.single, contains('getById failed at /items:'));
        expect(crash.breadcrumbs.single, isNot(contains('12345678909')));
        expect(crash.breadcrumbs.single, isNot(contains('blocked')));
      });

      test('getAll breadcrumb has the status code', () async {
        final repo = _TestRepo(
          client: _RejectingHttpClient(),
          adapter: _TestAdapter(),
        );

        await expectLater(repo.getAll(), throwsA(isA<NanoHttpError>()));

        expect(
          crash.breadcrumbs.single,
          endsWith('getAll failed at /items: NanoHttpError(statusCode: 422)'),
        );
      });

      test('parse error reason has no id', () async {
        final repo = _TestRepo(
          client: _MockHttpClient(responseData: {'invalid': 'payload'}),
          adapter: _ThrowingAdapter(),
        );

        await expectLater(
          repo.getById('12345678909'),
          throwsA(isA<FormatException>()),
        );

        expect(crash.reasons.single, endsWith('at /items'));
      });
    });
  });
}

/// Client whose server refuses every GET with personal data in the message.
class _RejectingHttpClient extends _MockHttpClient {
  @override
  Future<NanoHttpResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async => throw const NanoHttpError(
    message: 'Document 12345678909 blocked',
    statusCode: 422,
  );
}

class _TestEntity extends NanoEntity<String> {
  const _TestEntity({required super.id});

  Map<String, dynamic> toMap() => {'id': id};
}

class _TestAdapter extends NanoAdapter<_TestEntity> {
  @override
  _TestEntity fromMap(Map<String, dynamic> map) =>
      _TestEntity(id: map['id'] as String);

  @override
  Map<String, dynamic> toMap(_TestEntity entity) => entity.toMap();
}

class _ThrowingAdapter extends NanoAdapter<_TestEntity> {
  @override
  _TestEntity fromMap(Map<String, dynamic> map) {
    throw const FormatException('Corrupted entity JSON');
  }

  @override
  Map<String, dynamic> toMap(_TestEntity entity) => entity.toMap();
}

class _TestRepo extends NanoRepository<_TestEntity, String> {
  _TestRepo({required super.client, required super.adapter})
    : super(endpoint: '/items');
}

class _MockHttpClient implements NanoHttpClient {
  _MockHttpClient({this.shouldThrowOnNetwork = false, this.responseData});

  final bool shouldThrowOnNetwork;
  final Map<String, dynamic>? responseData;

  @override
  Future<NanoHttpResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    if (shouldThrowOnNetwork) {
      throw Exception('Network connection lost');
    }
    return NanoHttpResponse<T>(data: responseData as T?, statusCode: 200);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
