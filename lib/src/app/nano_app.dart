import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import '../router/nano_router.dart';
import '../router/observers/nano_route_observer.dart';
import '../scaffold/internal/nano_return_listener.dart';
import '../telemetry/nano_telemetry.dart';

/// The root application widget for apps using the nano-core framework.
///
/// Wraps [MaterialApp] and automatically configures [NanoRouter] navigation,
/// including navigatorKey, initialRoute, and onGenerateRoute handlers.
///
/// If telemetry observers are configured, automatically connects Flutter
/// framework and platform crash handlers, and registers [NanoRouteObserver]
/// for automated screen tracking.
class NanoApp extends StatefulWidget {
  /// Creates a [NanoApp] instance.
  const NanoApp({
    this.router,
    this.home,
    this.title = '',
    this.onGenerateTitle,
    this.theme,
    this.darkTheme,
    this.highContrastTheme,
    this.highContrastDarkTheme,
    this.themeMode = ThemeMode.system,
    this.color,
    this.locale,
    this.localizationsDelegates,
    this.localeListResolutionCallback,
    this.localeResolutionCallback,
    this.supportedLocales = const <Locale>[Locale('en', 'US')],
    this.debugShowMaterialGrid = false,
    this.showPerformanceOverlay = false,
    this.checkerboardOffscreenLayers = false,
    this.showSemanticsDebugger = false,
    this.debugShowCheckedModeBanner = true,
    this.shortcuts,
    this.actions,
    this.restorationScopeId,
    this.scrollBehavior,
    this.builder,
    this.navigatorObservers = const <NavigatorObserver>[],
    this.autoWireCrashHandlers = true,
    this.autoInjectRouteObserver = true,
    super.key,
  });

  /// The declarative [NanoRouter] instance managing navigation.
  final NanoRouter? router;

  /// The default widget for the default route of the app (when not using
  /// [router]).
  final Widget? home;

  /// A one-line description used for the device app switcher.
  final String title;

  /// If non-null, this callback is used to generate the title.
  final String Function(BuildContext)? onGenerateTitle;

  /// Default visual theme for the app.
  final ThemeData? theme;

  /// Visual theme for dark mode.
  final ThemeData? darkTheme;

  /// Visual theme for high contrast mode.
  final ThemeData? highContrastTheme;

  /// Visual theme for high contrast dark mode.
  final ThemeData? highContrastDarkTheme;

  /// Which theme to use (light, dark, or system).
  final ThemeMode? themeMode;

  /// Primary color to use for the application switcher.
  final Color? color;

  /// The initial locale for this app's widgets.
  final Locale? locale;

  /// The delegates for this app's [Localizations] widget.
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// Callback to resolve locale when multiple are available.
  final LocaleListResolutionCallback? localeListResolutionCallback;

  /// Callback to resolve single locale.
  final LocaleResolutionCallback? localeResolutionCallback;

  /// The list of locales that this app has been localized for.
  final Iterable<Locale> supportedLocales;

  /// Turns on a grid overlay for debugging material layout.
  final bool debugShowMaterialGrid;

  /// Turns on a performance overlay.
  final bool showPerformanceOverlay;

  /// Checkerboard offscreen layers.
  final bool checkerboardOffscreenLayers;

  /// Turns on an overlay showing semantics info.
  final bool showSemanticsDebugger;

  /// Shows the "DEBUG" banner in debug mode.
  final bool debugShowCheckedModeBanner;

  /// Keyboard shortcuts for the application.
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// Actions for the application.
  final Map<Type, Action<Intent>>? actions;

  /// State restoration scope ID.
  final String? restorationScopeId;

  /// Scroll behavior for the application.
  final ScrollBehavior? scrollBehavior;

  /// Builder for wrapping the root navigator or home widget.
  final TransitionBuilder? builder;

  /// Observers for the navigator.
  final List<NavigatorObserver> navigatorObservers;

  /// Whether to automatically wire global Flutter framework and platform error
  /// hooks into [NanoTelemetry.recordError]. Defaults to `true`.
  final bool autoWireCrashHandlers;

  /// Whether to automatically inject [NanoRouteObserver] if not already present
  /// when telemetry observers are active. Defaults to `true`.
  final bool autoInjectRouteObserver;

  static bool _handlersInstalled = false;

  /// Manually or globally registers [FlutterError.onError] and
  /// [PlatformDispatcher.instance.onError] to forward unhandled errors to
  /// [NanoTelemetry.recordError].
  static void setupGlobalErrorHandlers() {
    if (_handlersInstalled) return;
    _handlersInstalled = true;

    final originalOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      NanoTelemetry.recordError(
        details.exception,
        details.stack,
        reason: details.context?.toString() ?? 'Flutter framework error',
      );
      originalOnError?.call(details);
    };

    final originalPlatformOnError = PlatformDispatcher.instance.onError;
    PlatformDispatcher.instance.onError = (error, stack) {
      NanoTelemetry.recordError(
        error,
        stack,
        reason: 'Uncaught platform dispatcher error',
        fatal: true,
      );
      return originalPlatformOnError?.call(error, stack) ?? true;
    };
  }

  /// Resets the error handlers installation flag (primarily for unit testing).
  @visibleForTesting
  static void resetGlobalErrorHandlersFlag() {
    _handlersInstalled = false;
  }

  List<NavigatorObserver> _resolveObservers(
    List<NavigatorObserver> routerObservers,
    List<NavigatorObserver> appObservers,
    NanoPageObserver pageObserver,
  ) {
    final combined = [...routerObservers, ...appObservers, pageObserver];
    if (autoInjectRouteObserver &&
        (NanoTelemetry.instance.hasAnalyticsObservers ||
            NanoTelemetry.instance.hasCrashObservers)) {
      final hasRouteObserver = combined.any((o) => o is NanoRouteObserver);
      if (!hasRouteObserver) {
        combined.add(NanoRouteObserver(trackArguments: false));
      }
    }
    return combined;
  }

  @override
  State<NanoApp> createState() => _NanoAppState();

  Widget _build(NanoPageObserver pageObserver) {
    final effectiveRouter = router;

    if (autoWireCrashHandlers && NanoTelemetry.instance.hasCrashObservers) {
      setupGlobalErrorHandlers();
    }

    if (effectiveRouter != null) {
      return MaterialApp(
        key: key,
        navigatorKey: NanoRouter.navigatorKey,
        initialRoute: effectiveRouter.initialRoute,
        onGenerateRoute: effectiveRouter.onGenerateRoute,
        onGenerateInitialRoutes: effectiveRouter.onGenerateInitialRoutes,
        title: title,
        onGenerateTitle: onGenerateTitle,
        theme: theme,
        darkTheme: darkTheme,
        highContrastTheme: highContrastTheme,
        highContrastDarkTheme: highContrastDarkTheme,
        themeMode: themeMode,
        color: color,
        locale: locale,
        localizationsDelegates: localizationsDelegates,
        localeListResolutionCallback: localeListResolutionCallback,
        localeResolutionCallback: localeResolutionCallback,
        supportedLocales: supportedLocales,
        debugShowMaterialGrid: debugShowMaterialGrid,
        showPerformanceOverlay: showPerformanceOverlay,
        checkerboardOffscreenLayers: checkerboardOffscreenLayers,
        showSemanticsDebugger: showSemanticsDebugger,
        debugShowCheckedModeBanner: debugShowCheckedModeBanner,
        shortcuts: shortcuts,
        actions: actions,
        restorationScopeId: restorationScopeId,
        scrollBehavior: scrollBehavior,
        builder: builder,
        navigatorObservers: _resolveObservers(
          effectiveRouter.observers,
          navigatorObservers,
          pageObserver,
        ),
      );
    }

    return MaterialApp(
      key: key,
      home: home,
      title: title,
      onGenerateTitle: onGenerateTitle,
      theme: theme,
      darkTheme: darkTheme,
      highContrastTheme: highContrastTheme,
      highContrastDarkTheme: highContrastDarkTheme,
      themeMode: themeMode,
      color: color,
      locale: locale,
      localizationsDelegates: localizationsDelegates,
      localeListResolutionCallback: localeListResolutionCallback,
      localeResolutionCallback: localeResolutionCallback,
      supportedLocales: supportedLocales,
      debugShowMaterialGrid: debugShowMaterialGrid,
      showPerformanceOverlay: showPerformanceOverlay,
      checkerboardOffscreenLayers: checkerboardOffscreenLayers,
      showSemanticsDebugger: showSemanticsDebugger,
      debugShowCheckedModeBanner: debugShowCheckedModeBanner,
      shortcuts: shortcuts,
      actions: actions,
      restorationScopeId: restorationScopeId,
      scrollBehavior: scrollBehavior,
      builder: builder,
      navigatorObservers: _resolveObservers(
        const [],
        navigatorObservers,
        pageObserver,
      ),
    );
  }
}

class _NanoAppState extends State<NanoApp> with WidgetsBindingObserver {
  final NanoPageObserver _pageObserver = NanoPageObserver();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Flutter would open the link right away, without waiting for the sign-in.
  @override
  Future<bool> didPushRouteInformation(RouteInformation information) async {
    if (widget.router == null) return false;
    NanoRouter.openDeepLink('${information.uri}');
    return true;
  }

  @override
  Widget build(BuildContext context) => widget._build(_pageObserver);
}
