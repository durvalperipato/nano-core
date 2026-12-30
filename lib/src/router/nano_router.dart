import 'package:material_ui/material_ui.dart';

import '../logger/nano_logger.dart';
import 'internal/nano_deep_link.dart';
import 'internal/nano_guarded_page.dart';
import 'internal/nano_route_match.dart';
import 'internal/nano_route_matcher.dart';
import 'internal/nano_route_settings.dart';
import 'models/nano_paths.dart';
import 'models/nano_route_args.dart';
import 'models/nano_route_code.dart';
import 'models/nano_route_error.dart';
import 'routes/nano_animated_route.dart';
import 'routes/nano_group_route.dart';
import 'routes/nano_redirect_route.dart';
import 'routes/nano_route_base.dart';
import 'routes/nano_route_guard.dart';
import 'routes/nano_shell_route.dart';
import 'widgets/nano_error_page.dart';

/// Central declarative router manager for Flutter applications.
class NanoRouter {
  /// Creates a [NanoRouter] instance.
  NanoRouter({
    this.routes = const <NanoRouteBase>[],
    this.shells = const <NanoShellRoute<dynamic, dynamic>>[],
    this.initialRoute = NanoPaths.root,
    this.errorBuilder,
    this.observers = const [],
  }) {
    for (final route in routes) {
      _registerRoute(route, '', const []);
    }
    for (final shell in shells) {
      _registerRoute(shell, '', const []);
    }
  }

  /// Global navigator key shared across the app.
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  /// The list of navigation observers observing route changes.
  final List<NavigatorObserver> observers;

  /// The initial route path or name.
  final String initialRoute;

  /// The list of registered top-level routes.
  final List<NanoRouteBase> routes;

  /// The list of registered persistent shell routes.
  final List<NanoShellRoute<dynamic, dynamic>> shells;

  /// Custom error builder for not-found or unauthorized routes.
  final Widget Function(BuildContext context, NanoRouteError error)?
  errorBuilder;

  final Map<String, NanoRouteBase> _routeMap = {};
  final Map<String, String> _nameToPathMap = {};
  final Map<String, List<NanoRouteGuard>> _routeGuardsMap = {};
  final List<NanoRouteMatcher> _matchers = [];

  static NanoDeepLink? _pendingDeepLink;
  NanoGuardedPage? _shownPage;

  void _registerRoute(
    NanoRouteBase route,
    String parentPath,
    List<NanoRouteGuard> activeGuards,
  ) {
    final fullPath = _joinPaths(parentPath, route.path);
    final currentGuards = List<NanoRouteGuard>.from(activeGuards);

    if (route is NanoRouteGuard) currentGuards.add(route);

    if (route is! NanoGroupRoute && route is! NanoRouteGuard) {
      _routeMap[fullPath] = route;
      if (NanoRouteMatcher.isDynamicPattern(fullPath)) {
        _matchers.add(NanoRouteMatcher(pattern: fullPath, route: route));
      }
      if (currentGuards.isNotEmpty) _routeGuardsMap[fullPath] = currentGuards;
    }

    if (route.name != null && route.name!.isNotEmpty) {
      _nameToPathMap[route.name!] = fullPath;
    }

    for (final child in route.routes) {
      _registerRoute(child, fullPath, currentGuards);
    }
  }

  static const String _pathSeparator = '/';
  static const String _notFoundTemplate = '/404';

  String _joinPaths(String parent, String child) {
    if (child.isEmpty) return parent.isEmpty ? NanoPaths.root : parent;
    if (parent.isEmpty || parent == NanoPaths.root) {
      return child.startsWith(_pathSeparator) ? child : '$_pathSeparator$child';
    }
    final cleanParent = parent.endsWith(_pathSeparator)
        ? parent.substring(0, parent.length - 1)
        : parent;
    final cleanChild = child.startsWith(_pathSeparator)
        ? child.substring(1)
        : child;
    return '$cleanParent$_pathSeparator$cleanChild';
  }

  /// Finds the route of [path]: exact matches first, then dynamic patterns.
  NanoRouteMatch? _match(String path) {
    final route = _routeMap[path];
    if (route != null) {
      return NanoRouteMatch(
        route: route,
        canonicalPath: path,
        pathParameters: const {},
      );
    }
    for (final matcher in _matchers) {
      final match = matcher.match(path);
      if (match != null) return match;
    }
    return null;
  }

  /// Generates the first pages like Flutter does (`/`, each parent path, then
  /// [requested]), but skips parents without a route of their own: they would
  /// leave an error page under the first screen. An invalid address opens
  /// [initialRoute].
  List<Route<dynamic>> onGenerateInitialRoutes(String requested) {
    final deepLink = NanoDeepLink.tryParse(requested);
    if (deepLink == null) {
      return [onGenerateRoute(RouteSettings(name: initialRoute))];
    }
    // Android and iOS may send the whole web address.
    final uri = deepLink.uri;
    if (uri.hasScheme && uri.path.startsWith(_pathSeparator)) {
      return onGenerateInitialRoutes(
        uri.hasQuery ? '${uri.path}?${uri.query}' : uri.path,
      );
    }
    final path = requested.split(RegExp('[?#]')).first;
    final segments = path.split(_pathSeparator).where((s) => s.isNotEmpty);
    final parents = [
      if (path.startsWith(_pathSeparator))
        for (var i = 0; i < segments.length; i++)
          '$_pathSeparator${segments.take(i).join(_pathSeparator)}',
    ];
    return [
      for (final parent in parents)
        if (_match(parent) case NanoRouteMatch(
          :final canonicalPath,
        ) when !canonicalPath.contains('*'))
          onGenerateRoute(RouteSettings(name: parent)),
      onGenerateRoute(RouteSettings(name: requested, arguments: deepLink)),
    ];
  }

  /// Opens the pending deep link above [page], which has just been shown, once
  /// the user is let in, unless the link leads to that same page.
  void _openPendingDeepLink(BuildContext context, NanoGuardedPage page) {
    // The same page again: only a dialog was closed.
    if (identical(page, _shownPage)) return;
    _shownPage = page;

    final deepLink = _pendingDeepLink;
    if (deepLink == null || deepLink.hasAccess?.call(context) == false) return;
    _pendingDeepLink = null;
    if (deepLink.uri.path == page.path) return;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => toNamed<void>('${deepLink.uri}', arguments: deepLink),
    );
  }

  /// Generates Flutter [Route] from [RouteSettings].
  Route<dynamic> onGenerateRoute(RouteSettings settings) =>
      switch (settings.arguments) {
        NanoDeepLink(:final uri, :final data) => _buildRoute(
          RouteSettings(name: '$uri', arguments: data),
          isDeepLink: true,
        ),
        _ => _buildRoute(settings),
      };

  Route<dynamic> _buildRoute(
    RouteSettings settings, {
    bool isDeepLink = false,
  }) {
    final requested = settings.name ?? initialRoute;

    // Parse URI to separate path from query parameters
    final uri = Uri.tryParse(requested) ?? Uri(path: requested);
    final rawRequestedPath = uri.path.isEmpty ? initialRoute : uri.path;
    final queryParams = uri.queryParameters;

    // Resolve route name to path if applicable
    final path = _nameToPathMap[rawRequestedPath] ?? rawRequestedPath;

    final match = _match(path);
    final route = match?.route;
    final matchedCanonicalPath = match?.canonicalPath ?? path;
    final pathParams = match?.pathParameters ?? const <String, String>{};

    if (route == null) {
      NanoLogger.debug(
        'No route matches "$path": the error page was opened.',
        tag: 'NanoRouter',
      );
      return MaterialPageRoute<dynamic>(
        settings: NanoRouteSettings(settings, template: _notFoundTemplate),
        builder: (context) => NanoErrorPage(
          error: NanoRouteError(
            path: path,
            code: NanoRouteCode.notFound,
            message: 'Route "$path" not found.',
          ),
          errorBuilder: errorBuilder,
        ),
      );
    }

    if (route is NanoRedirectRoute) {
      final target = _nameToPathMap[route.redirectTo] ?? route.redirectTo;
      return _buildRoute(
        RouteSettings(name: target, arguments: settings.arguments),
        isDeepLink: isDeepLink,
      );
    }

    final args = NanoRouteArgs(
      data: settings.arguments,
      pathParameters: pathParams,
      queryParameters: queryParams,
    );

    final page = NanoGuardedPage(
      route: route,
      path: path,
      args: args,
      guards: _routeGuardsMap[matchedCanonicalPath] ?? const [],
      nameToPathMap: _nameToPathMap,
      initialRoute: initialRoute,
      onShown: _openPendingDeepLink,
      onDeepLinkMustWait: isDeepLink
          ? (guard) => _pendingDeepLink = NanoDeepLink(
              uri,
              data: settings.arguments,
              hasAccess: (context) => guard.hasAccess(context, args) ?? false,
            )
          : null,
    );

    if (route is NanoAnimatedRoute) {
      return PageRouteBuilder<dynamic>(
        settings: NanoRouteSettings(settings, template: matchedCanonicalPath),
        transitionDuration: route.transitionDuration,
        reverseTransitionDuration: route.reverseTransitionDuration,
        opaque: route.opaque,
        barrierDismissible: route.barrierDismissible,
        barrierColor: route.barrierColor,
        barrierLabel: route.barrierLabel,
        maintainState: route.maintainState,
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionsBuilder: route.transitionBuilder,
      );
    }

    return MaterialPageRoute<dynamic>(
      settings: NanoRouteSettings(settings, template: matchedCanonicalPath),
      builder: (context) => page,
    );
  }

  /// Opens [link], such as the address sent in a push notification.
  ///
  /// When a [NanoProtectedRoute] does not let the user in yet, the link waits
  /// and opens above the first page shown after the sign-in. An invalid address
  /// is ignored.
  static void openDeepLink(String link, {Object? arguments}) {
    final deepLink = NanoDeepLink.tryParse(link, data: arguments);
    if (deepLink == null) return;
    if (navigatorKey.currentState == null) {
      _pendingDeepLink = deepLink;
      return;
    }
    toNamed<void>('${deepLink.uri}', arguments: deepLink);
  }

  /// Navigates to a named route (accepts route name or path).
  static Future<T?> toNamed<T extends Object?>(
    String pathOrName, {
    Object? arguments,
  }) {
    final state = navigatorKey.currentState;
    if (state == null) return Future.value();
    return state.pushNamed<T>(pathOrName, arguments: arguments);
  }

  /// Replaces the current route with a named route.
  static Future<T?> toReplacementNamed<T extends Object?, TO extends Object?>(
    String pathOrName, {
    TO? result,
    Object? arguments,
  }) {
    final state = navigatorKey.currentState;
    if (state == null) return Future.value();
    return state.pushReplacementNamed<T, TO>(
      pathOrName,
      result: result,
      arguments: arguments,
    );
  }

  /// Clears the navigation stack and navigates to a named route.
  static Future<T?> toAndRemoveUntilNamed<T extends Object?>(
    String pathOrName, {
    bool Function(Route<dynamic>)? predicate,
    Object? arguments,
  }) {
    final state = navigatorKey.currentState;
    if (state == null) return Future.value();
    return state.pushNamedAndRemoveUntil<T>(
      pathOrName,
      predicate ?? (route) => false,
      arguments: arguments,
    );
  }

  /// Pops the current route off the navigator.
  static void back<T extends Object?>([T? result]) {
    final state = navigatorKey.currentState;
    if (state != null && state.canPop()) state.pop<T>(result);
  }
}
