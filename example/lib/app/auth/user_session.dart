import 'package:nano_core/nano_core.dart';

/// The signed-in user.
class UserSession extends NanoUserSession {
  /// Creates a [UserSession] instance.
  const UserSession({required this.id, required this.name, super.roles});

  /// Unique identifier of the user.
  final String id;

  /// Display name of the user.
  final String name;

  @override
  List<Object?> get props => [...super.props, id, name];
}
