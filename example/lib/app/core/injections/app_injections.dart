import 'package:nano_core/nano_core.dart';
import '../../auth/auth_repository.dart';
import '../../mocks/mock_http_client.dart';
import '../../mocks/mock_token_storage.dart';

/// Global application-level dependency injection configuration.
///
/// Registers core services (such as [NanoHttpClient]) available application-wide.
class AppInjections extends NanoInjections {
  /// Creates a new [AppInjections] instance for the root scope.
  AppInjections() : super(scope: 'global');

  @override
  void binds(GetIt i) {
    final authRepository = AuthRepository(storage: MockTokenStorage());
    i.registerSingleton<AuthRepository>(authRepository);

    // Register default framework services (HTTP client, Cache, and Pagination) once:
    NanoDefaultInjections.init(
      i,
      client: MockHttpClient([
        NanoAuthInterceptor(
          authRepository: authRepository,
          excludePaths: const ['/auth/login'],
        ),
        const NanoHttpLogInterceptor(),
      ]),
      cache: NanoMemoryCache(defaultTtl: const Duration(minutes: 5)),
      pagination: const NanoOffsetPagination(pageSize: 4),
    );
  }
}
