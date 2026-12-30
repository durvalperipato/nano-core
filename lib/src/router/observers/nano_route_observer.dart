import 'package:flutter/widgets.dart';
import '../../telemetry/nano_telemetry.dart';
import '../internal/nano_route_settings.dart';
import '../models/nano_route_args.dart';

/// A specialized navigation observer providing high-level callbacks for
/// route lifecycle, screen tracking, and telemetry in nano-core.
class NanoRouteObserver extends NavigatorObserver {
  /// Creates a [NanoRouteObserver] instance.
  NanoRouteObserver({
    this.onRouteChange,
    this.onRoutePushed,
    this.onRoutePopped,
    this.onRouteReplaced,
    this.onRouteRemoved,
    this.autoTrackScreens = true,
    this.trackArguments = true,
  });

  /// Called whenever the active route changes (push, pop, or replace).
  ///
  /// Provides the previous route path `from`, the new route path `to`, and
  /// any route arguments `args` associated with the destination route.
  final void Function(String? from, String? to, NanoRouteArgs args)?
  onRouteChange;

  /// Called when a new route is pushed onto the navigation stack.
  final void Function(String path, NanoRouteArgs args)? onRoutePushed;

  /// Called when the active route is popped off the navigation stack.
  final void Function(String path, String? previousPath)? onRoutePopped;

  /// Called when a route is replaced by another route in the navigation stack.
  final void Function(String newPath, String? oldPath)? onRouteReplaced;

  /// Called when a route is removed from the navigation stack.
  final void Function(String path)? onRouteRemoved;

  /// Whether to automatically track screen views and navigation breadcrumbs
  /// through [NanoTelemetry]. Defaults to `true`.
  ///
  /// The screen name is the route template (e.g. `/product/:id`), or the route
  /// name without query and fragment when `NanoRouter` did not generate it.
  final bool autoTrackScreens;

  /// Whether to send the in-memory route arguments as screen parameters when
  /// they are a [Map]. They may hold personal data (documents, amounts): the
  /// observer that `NanoApp` injects sets this to `false`.
  final bool trackArguments;

  Map<String, dynamic>? _extractParameters(Object? data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) {
      return data.map((key, value) => MapEntry(key.toString(), value));
    }
    return null;
  }

  /// The URL itself never goes to telemetry: it may carry tokens and ids.
  static String _screenName(Route<dynamic> route) => switch (route.settings) {
    NanoRouteSettings(:final template) => template,
    RouteSettings(:final name) => (name ?? '').split(RegExp('[?#]')).first,
  };

  void _track(
    Route<dynamic> route,
    NanoRouteArgs args, {
    required String action,
  }) {
    final screenName = _screenName(route);
    if (!autoTrackScreens || screenName.isEmpty) return;
    final params = trackArguments ? _extractParameters(args.data) : null;
    NanoTelemetry.onScreenView(screenName, parameters: params);
    NanoTelemetry.log('Navigation: $action -> $screenName');
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    final to = route.settings.name ?? '';
    final from = previousRoute?.settings.name;
    final args = NanoRouteArgs(data: route.settings.arguments);

    if (to.isNotEmpty) {
      onRoutePushed?.call(to, args);
      onRouteChange?.call(from, to, args);
      if (route is PageRoute) {
        _track(route, args, action: 'push');
      }
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    final from = route.settings.name ?? '';
    final to = previousRoute?.settings.name;
    final args = NanoRouteArgs(data: previousRoute?.settings.arguments);

    if (from.isNotEmpty) {
      onRoutePopped?.call(from, to);
      onRouteChange?.call(from, to, args);
      if (previousRoute is PageRoute) {
        _track(previousRoute, args, action: 'pop back to');
      }
    }
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    final to = newRoute?.settings.name ?? '';
    final from = oldRoute?.settings.name;
    final args = NanoRouteArgs(data: newRoute?.settings.arguments);

    if (to.isNotEmpty) {
      onRouteReplaced?.call(to, from);
      onRouteChange?.call(from, to, args);
      if (newRoute is PageRoute) {
        _track(newRoute, args, action: 'replace');
      }
    }
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didRemove(route, previousRoute);
    final path = route.settings.name ?? '';
    if (path.isNotEmpty) {
      onRouteRemoved?.call(path);
      if (route is PageRoute) {
        NanoTelemetry.log('Navigation: removed -> ${_screenName(route)}');
      }
    }
  }
}
