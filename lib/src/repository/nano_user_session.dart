import '../equatable/nano_equatable.dart';

/// Base class for the signed-in user, with the [roles] sent by the server.
///
/// Roles only hide screens and buttons in the app: the server is the one that
/// blocks the action.
abstract class NanoUserSession extends NanoEquatable {
  /// Creates a [NanoUserSession]. Without [roles], the user has none.
  const NanoUserSession({Set<String>? roles}) : roles = roles ?? const {};

  /// The roles of the user.
  final Set<String> roles;

  /// Whether the user has [role].
  bool hasRole(String role) => roles.contains(role);

  /// Whether the user has every one of [roles].
  bool hasAllRoles(Set<String> roles) => this.roles.containsAll(roles);

  /// Whether the user has at least one of [roles].
  bool hasAnyRoles(Set<String> roles) => roles.any(hasRole);

  @override
  List<Object?> get props => roles.toList()..sort();
}
