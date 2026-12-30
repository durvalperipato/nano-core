import 'package:flutter_test/flutter_test.dart';
import 'package:nano_core/nano_core.dart';

class ServiceA {
  final String name = 'ServiceA';
}

class SampleScopeInjections extends NanoInjections {
  const SampleScopeInjections() : super(scope: 'sample_scope');

  @override
  void binds(GetIt i) {
    i.registerLazySingleton<ServiceA>(ServiceA.new);
  }
}

class AsyncScopeInjections extends NanoInjections {
  const AsyncScopeInjections() : super(scope: 'async_scope');

  @override
  Future<void> binds(GetIt i) async {
    await Future<void>.delayed(const Duration(milliseconds: 10));
    i.registerSingleton<ServiceA>(ServiceA());
  }
}

class FailingScopeInjections extends NanoInjections {
  FailingScopeInjections() : super(scope: 'failing_scope');

  bool fails = true;

  @override
  Future<void> binds(GetIt i) async {
    await Future<void>.delayed(Duration.zero);
    if (fails) throw StateError('no connection');
    i.registerSingleton<ServiceA>(ServiceA());
  }
}

class FailingSyncScopeInjections extends NanoInjections {
  const FailingSyncScopeInjections() : super(scope: 'failing_sync_scope');

  @override
  void binds(GetIt i) => throw StateError('no connection');
}

void main() {
  group('NanoInjections', () {
    tearDown(() async {
      await GetIt.I.reset();
    });

    test('initScope and dropScope manage GetIt scope lifecycle correctly',
        () async {
      const injections = SampleScopeInjections();
      expect(GetIt.I.hasScope('sample_scope'), isFalse);

      await injections.initScope();
      expect(GetIt.I.hasScope('sample_scope'), isTrue);
      expect(GetIt.I.isRegistered<ServiceA>(), isTrue);
      expect(GetIt.I<ServiceA>().name, 'ServiceA');

      injections.dropScope();
      await Future<void>.delayed(Duration.zero);
      expect(GetIt.I.hasScope('sample_scope'), isFalse);
    });

    test('call() operator invokes initScope', () async {
      const injections = SampleScopeInjections();
      expect(GetIt.I.hasScope('sample_scope'), isFalse);

      await injections();
      expect(GetIt.I.hasScope('sample_scope'), isTrue);

      injections.dropScope();
      await Future<void>.delayed(Duration.zero);
    });

    test('handles async bindings correctly', () async {
      const injections = AsyncScopeInjections();
      await injections();

      expect(GetIt.I.hasScope('async_scope'), isTrue);
      expect(GetIt.I.isRegistered<ServiceA>(), isTrue);

      injections.dropScope();
      await Future<void>.delayed(Duration.zero);
    });

    test('a failed async binds throws, drops the scope and can be retried',
        () async {
      final injections = FailingScopeInjections();

      await expectLater(
        injections().timeout(const Duration(seconds: 2)),
        throwsStateError,
      );
      expect(GetIt.I.hasScope('failing_scope'), isFalse);

      injections.fails = false;
      await injections();
      expect(GetIt.I.isRegistered<ServiceA>(), isTrue);
    });

    test('a failed sync binds throws and drops the scope', () async {
      await expectLater(
        const FailingSyncScopeInjections()(),
        throwsStateError,
      );
      expect(GetIt.I.hasScope('failing_sync_scope'), isFalse);
    });
  });
}
