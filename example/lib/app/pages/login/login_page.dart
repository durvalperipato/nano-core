import 'package:material_ui/material_ui.dart';
import 'package:nano_core/nano_core.dart';
import 'login_controller.dart';
import 'login_injections.dart';
import 'login_messages.dart';
import 'login_state.dart';

/// Login page demonstrating authentication redirects and protected routes.
class LoginPage extends StatefulWidget {
  /// Creates a [LoginPage] widget.
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends NanoStatePage<LoginPage, LoginController> {
  @override
  NanoInjections get injections => const LoginInjections();

  @override
  Widget build(BuildContext context) {
    return NanoScaffold<LoginState, LoginMessages>(
      controller: controller,
      header: (context, _) => AppBar(
        title: const Text('Authentication'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.back(),
        ),
      ),
      builder: (context, _) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6366F1).withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.lock_outline,
                        size: 40,
                        color: Color(0xFF6366F1),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Protected Area Access',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'You were redirected by NanoProtectedRoute because you are not authenticated.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: NanoCommandBuilder<void>(
                        command: controller.signInCommand,
                        builder: (context, state) => ElevatedButton.icon(
                          onPressed: state is LoadingState
                              ? null
                              : controller.signInCommand.run,
                          icon: const Icon(Icons.login),
                          label: Text(
                            state is LoadingState ? 'Signing in...' : 'Sign In',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
