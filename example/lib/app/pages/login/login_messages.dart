import 'package:material_ui/material_ui.dart';
import 'package:nano_core/nano_core.dart';
import '../../core/extensions/l10n_extension.dart';

/// Messages of the login page.
enum LoginMessages implements NanoMessageKey {
  /// The server did not accept the sign-in.
  signInFailed;

  @override
  String Function(BuildContext) get message =>
      (context) => switch (this) {
        .signInFailed => context.l10n.errorBackend,
      };
}
