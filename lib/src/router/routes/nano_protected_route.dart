import 'package:flutter/widgets.dart';
import '../models/nano_route_args.dart';
import 'nano_route_guard.dart';

/// A route guard wrapper that enforces synchronous access permissions for all
/// child [routes].
///
/// If [hasAccess] returns `false`, navigation redirects to [redirectTo].
class NanoProtectedRoute extends NanoRouteGuard {
  /// Creates a [NanoProtectedRoute] guard wrapper.
  NanoProtectedRoute({
    required super.redirectTo,
    required this.hasAccess,
    required super.routes,
    super.path = '',
    super.name,
  });

  /// Evaluates whether the user has access to view routes wrapped by this
  /// guard.
  ///
  /// - `true`: opens the page.
  /// - `false`: goes to [redirectTo].
  /// - `null`: the app is still checking the user. The page never opens; the
  ///   one below stays on screen, and a deep link waits for the answer.
  final bool? Function(BuildContext context, NanoRouteArgs args) hasAccess;
}
