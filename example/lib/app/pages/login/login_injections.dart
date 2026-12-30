import 'package:nano_core/nano_core.dart';
import '../../auth/auth_repository.dart';
import 'login_controller.dart';

/// Injections scope for the login page.
class LoginInjections extends NanoInjections {
  /// Creates a new [LoginInjections] scope.
  const LoginInjections() : super(scope: 'login_page');

  @override
  void binds(GetIt i) {
    i.registerFactory<LoginController>(
      () => LoginController(authRepository: i<AuthRepository>()),
    );
  }
}
