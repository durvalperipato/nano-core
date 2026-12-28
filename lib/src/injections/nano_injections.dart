import 'dart:async';
import 'package:get_it/get_it.dart';

/// An abstract class to manage dependency injection scopes using [GetIt].
abstract class NanoInjections {
  /// Constructor that requires the [scope] name.
  const NanoInjections({required this.scope});

  /// The name of the scope to be managed.
  final String scope;

  /// Method to register dependencies within the specified scope.
  ///
  /// Supports both synchronous and asynchronous registrations.
  FutureOr<void> binds(GetIt i);

  /// Initializes the dependency injection scope and waits for all async
  /// singletons to become ready.
  ///
  /// If [binds] fails, drops the scope, so it can be tried again, and throws
  /// the original error.
  Future<void> initScope() async {
    if (GetIt.I.hasScope(scope)) return;
    FutureOr<void> binding;
    GetIt.I.pushNewScope(scopeName: scope, init: (i) => binding = binds(i));
    try {
      await binding;
      await GetIt.I.allReady();
    } catch (_) {
      if (GetIt.I.hasScope(scope)) await GetIt.I.dropScope(scope);
      rethrow;
    }
  }

  /// Callable invocation allowing `await const AppInjections()()` to
  /// initialize the scope and resolve all async dependencies.
  Future<void> call() => initScope();

  /// Drops the managed dependency injection scope.
  void dropScope() {
    if (GetIt.I.hasScope(scope)) GetIt.I.dropScope(scope);
  }
}
