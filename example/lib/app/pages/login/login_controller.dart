import 'package:nano_core/nano_core.dart';
import '../../auth/auth_repository.dart';
import '../../core/routes/app_route_names.dart';
import 'login_messages.dart';
import 'login_state.dart';

/// Controller that signs the user in.
class LoginController extends NanoController<LoginState> {
  /// Creates a new [LoginController] instance.
  LoginController({
    required this.authRepository,
    super.initialState = const LoginState(),
  });

  /// Repository that signs the user in and keeps the session.
  final AuthRepository authRepository;

  /// Signs in and goes to the showcase. A waiting deep link opens above it.
  late final NanoCommand0<void> signInCommand = nanoCommand0(
    authRepository.signIn,
    onSuccess: (_) => emitNavigation(AppRouteNames.showcase, mode: .clearStack),
    onError: (_) => emitWarning(key: LoginMessages.signInFailed),
  );

  @override
  Future<void> init(String? id) async {}
}
