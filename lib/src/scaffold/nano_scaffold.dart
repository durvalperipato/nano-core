import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';

import '../components/loading/nano_loading_overlay.dart';
import '../components/nano_toast.dart';
import '../connectivity/nano_connectivity.dart';
import '../connectivity/nano_connectivity_status.dart';
import '../controller/nano_controller.dart';
import '../extensions/nano_navigation_extension.dart';
import '../router/models/nano_navigation_event.dart';
import '../router/models/nano_navigation_mode.dart';
import '../state/nano_message_key.dart';
import '../state/nano_state.dart';
import '../state/nano_state_observable.dart';
import '../state/nano_view_state.dart';
import 'internal/nano_return_listener.dart';
import 'widgets/nano_scaffold_builder.dart';

/// [NanoScaffold] is the reactive base page layout structure in nano-core.
///
/// Generic over [ViewState], where [ViewState] represents the page's
/// [NanoViewState], and [MessageKey], where [MessageKey] represents the
/// strongly typed [NanoMessageKey].
///
/// Supports:
/// - [header]: Top navigation bar builder receiving context and [NanoState].
/// - [headerHeight]: Custom height for [header]. Defaults to [kToolbarHeight].
/// - [drawer]: Side drawer builder receiving context and [NanoState].
/// - [footer]: Bottom navigation bar or footer builder.
/// - [floatingActionButton]: Floating action button builder.
/// - Automatic state observation via [NanoStateObservable] (such as
///   [NanoController], BLoC, Cubit, or MobX adapters) to display loading
///   overlays, custom error/warning/success toasts via [NanoToast], or
///   custom callbacks.
/// - Passes the current [NanoState] directly to [builder], [header],
///   [footer], [drawer], and [floatingActionButton].
/// - Notification & feedback priority order on `ErrorState` / `WarningState`:
///   1. `onCustomError` / `onCustomWarning` callback (if provided).
///   2. `key.message(context)` from strongly typed [NanoMessageKey]
///      (if non-empty).
///   3. `defaultErrorMessage` / `defaultWarningMessage` fallback
///      (if non-empty).
///   4. Silent no-op if no message is resolved (prevents blank toast cards).
/// - Strongly-typed message callbacks [onCustomError] and [onCustomWarning]
///   using [MessageKey].
/// - Customizable [loadingWidget] overlay when the state is [LoadingState].
/// - Reactive [connectivity] observation with [connectivityBuilder] and
///   [onConnectivityChanged] hook.
/// - [onReturnToPage] to refresh the page when the user comes back to it.
class NanoScaffold<
  ViewState extends NanoViewState,
  MessageKey extends NanoMessageKey
>
    extends StatefulWidget {
  /// Creates a [NanoScaffold] widget layout.
  const NanoScaffold({
    required this.builder,
    this.controller,
    this.header,
    this.headerHeight = kToolbarHeight,
    this.drawer,
    this.footer,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.backgroundColor,
    this.resizeToAvoidBottomInset,
    this.loadingWidget,
    this.connectivity,
    this.connectivityBuilder,
    this.onConnectivityChanged,
    this.onCustomError,
    this.onCustomWarning,
    this.onCustomSuccess,
    this.defaultErrorMessage,
    this.defaultWarningMessage,
    this.listener,
    this.autoNavigate = true,
    this.onNavigate,
    this.onReturnToPage,
    super.key,
  });

  /// Optional reactive state observable (such as [NanoController] or custom
  /// BLoC / MobX adapter) managing page state.
  final NanoStateObservable<ViewState>? controller;

  /// Optional connectivity observable. If null, attempts to resolve from
  /// [GetIt] if registered.
  final NanoConnectivity? connectivity;

  /// Optional custom connectivity widget builder receiving the active
  /// [NanoConnectivityStatus]. Return a widget to render an overlay/banner
  /// or null to render nothing.
  final Widget? Function(BuildContext context, NanoConnectivityStatus status)?
  connectivityBuilder;

  /// Optional callback triggered when network connectivity status changes.
  final void Function(NanoConnectivityStatus status)? onConnectivityChanged;

  /// Top navigation bar or header builder (Web Navbar, Mobile AppBar).
  final Widget? Function(BuildContext context, NanoState<ViewState> state)?
  header;

  /// Custom height for [header]. Defaults to [kToolbarHeight].
  final double headerHeight;

  /// Side navigation drawer builder.
  final Widget? Function(BuildContext context, NanoState<ViewState> state)?
  drawer;

  /// Bottom navigation bar or footer builder.
  final Widget? Function(BuildContext context, NanoState<ViewState> state)?
  footer;

  /// Floating action button builder.
  final Widget? Function(BuildContext context, NanoState<ViewState> state)?
  floatingActionButton;

  /// Optional location for the [floatingActionButton].
  final FloatingActionButtonLocation? floatingActionButtonLocation;

  /// Page background color.
  final Color? backgroundColor;

  /// Whether to resize contents when soft keyboard appears.
  final bool? resizeToAvoidBottomInset;

  /// Optional custom loading widget displayed when state is [LoadingState].
  ///
  /// Defaults to [NanoLoadingOverlay].
  final Widget? loadingWidget;

  /// Optional custom error callback. If null, displays default
  /// [NanoToast.showError].
  final void Function(MessageKey? error)? onCustomError;

  /// Optional custom warning callback. If null, displays default
  /// [NanoToast.showWarning].
  final void Function(MessageKey? warning)? onCustomWarning;

  /// Optional custom success callback. If null, displays default
  /// [NanoToast.showSuccess].
  final void Function(MessageKey? success)? onCustomSuccess;

  /// Optional fallback error message displayed when state error key is null
  /// or empty.
  final String? defaultErrorMessage;

  /// Optional fallback warning message displayed when state warning key is null
  /// or empty.
  final String? defaultWarningMessage;

  /// Optional side-effect listener invoked whenever the controller state
  /// changes (useful for navigation, dialogs, and analytics).
  final void Function(BuildContext context, NanoState<ViewState> state)?
  listener;

  /// Whether navigation events emitted by [controller] should be handled
  /// automatically by [NanoScaffold]. Defaults to `true`.
  final bool autoNavigate;

  /// Optional custom interceptor callback invoked when a [NanoNavigationEvent]
  /// is emitted.
  ///
  /// - Return `true` to signal that the event was handled, skipping execution.
  /// - Return `false` to delegate execution to default [autoNavigate].
  final bool Function(BuildContext context, NanoNavigationEvent event)?
  onNavigate;

  /// Called when the user comes back to this page because the page opened
  /// above it closed, no matter who opened it: a tap, the controller or a
  /// deep link. Dialogs, bottom sheets and returning to the app from the
  /// background do not call it.
  ///
  /// Use it to refresh the page. Do not also wait for the navigation to end,
  /// or the page refreshes twice.
  /// It needs `NanoApp` at the root of the app.
  final VoidCallback? onReturnToPage;

  /// Main page content builder, receiving current context and [NanoState].
  final Widget Function(BuildContext context, NanoState<ViewState> state)
  builder;

  @override
  State<NanoScaffold<ViewState, MessageKey>> createState() =>
      _NanoScaffoldState<ViewState, MessageKey>();
}

class _NanoScaffoldState<
  ViewState extends NanoViewState,
  MessageKey extends NanoMessageKey
>
    extends State<NanoScaffold<ViewState, MessageKey>> {
  NanoConnectivity? _connectivity;

  @override
  void initState() {
    super.initState();
    _subscribeController(widget.controller);
    _resolveAndSubscribeConnectivity();
  }

  @override
  void didUpdateWidget(
    covariant NanoScaffold<ViewState, MessageKey> oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _unsubscribeController(oldWidget.controller);
      _subscribeController(widget.controller);
    }
    if (oldWidget.connectivity != widget.connectivity) {
      _unsubscribeConnectivity(_connectivity);
      _resolveAndSubscribeConnectivity();
    }
  }

  @override
  void dispose() {
    _unsubscribeController(widget.controller);
    _unsubscribeConnectivity(_connectivity);
    super.dispose();
  }

  void _resolveAndSubscribeConnectivity() {
    _connectivity =
        widget.connectivity ??
        (GetIt.I.isRegistered<NanoConnectivity>()
            ? GetIt.I<NanoConnectivity>()
            : null);
    _connectivity?.addListener(_onConnectivityChanged);
  }

  void _unsubscribeConnectivity(NanoConnectivity? connectivity) =>
      connectivity?.removeListener(_onConnectivityChanged);

  void _onConnectivityChanged() {
    final connectivity = _connectivity;
    if (connectivity == null) return;
    widget.onConnectivityChanged?.call(connectivity.status);
    setState(() {});
  }

  void _subscribeController(NanoStateObservable<ViewState>? controller) {
    controller?.addListener(_onStateChanged);
    controller?.navigation?.addListener(_onNavigationEvent);
  }

  void _unsubscribeController(NanoStateObservable<ViewState>? controller) {
    controller?.removeListener(_onStateChanged);
    controller?.navigation?.removeListener(_onNavigationEvent);
  }

  void _onNavigationEvent() {
    final event = widget.controller?.navigation?.value;
    if (event == null || !mounted) return;

    final handled = widget.onNavigate?.call(context, event) ?? false;
    if (handled) return;

    if (!widget.autoNavigate) return;

    switch (event.mode) {
      case NanoNavigationMode.push:
        context.toNamed(event.routeName, arguments: event.args);
      case NanoNavigationMode.replace:
        context.toReplacementNamed(event.routeName, arguments: event.args);
      case NanoNavigationMode.pop:
        context.back(event.args);
      case NanoNavigationMode.clearStack:
        context.toAndRemoveUntilNamed(event.routeName, arguments: event.args);
    }
  }

  /// The message of [key], or [fallback] when it is `null` or empty.
  String _messageOf(NanoMessageKey? key, String? fallback) {
    final message = key?.message(context) ?? '';
    return message.trim().isNotEmpty ? message : fallback ?? '';
  }

  void _onStateChanged() {
    final controller = widget.controller;
    if (controller == null) return;

    final state = controller.state;

    setState(() {});

    widget.listener?.call(context, state);

    if (state case ErrorState(:final key)) {
      final typedKey = key is MessageKey ? key : null;
      if (widget.onCustomError != null) {
        widget.onCustomError!(typedKey);
      } else {
        final message = _messageOf(key, widget.defaultErrorMessage);
        if (message.trim().isNotEmpty) {
          NanoToast.showError(context, message);
        }
      }
    } else if (state case WarningState(:final key)) {
      final typedKey = key is MessageKey ? key : null;
      if (widget.onCustomWarning != null) {
        widget.onCustomWarning!(typedKey);
      } else {
        final message = _messageOf(key, widget.defaultWarningMessage);
        if (message.trim().isNotEmpty) {
          NanoToast.showWarning(context, message);
        }
      }
    } else if (state case SuccessState(:final key)) {
      final typedKey = key is MessageKey ? key : null;
      if (widget.onCustomSuccess != null) {
        widget.onCustomSuccess!(typedKey);
      } else {
        final message = key?.message(context) ?? '';
        if (message.trim().isNotEmpty) {
          NanoToast.showSuccess(context, message);
        }
      }
    }
  }

  Widget? _buildConnectivityWidget() {
    final connectivity = _connectivity;
    final builder = widget.connectivityBuilder;
    if (connectivity != null && builder != null) {
      return builder(context, connectivity.status);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.controller?.state ?? InitialState<ViewState>();
    return NanoReturnListener(
      onReturnToPage: widget.onReturnToPage,
      child: NanoScaffoldBuilder<ViewState>(
        state: state,
        header: widget.header,
        headerHeight: widget.headerHeight,
        drawer: widget.drawer,
        footer: widget.footer,
        floatingActionButton: widget.floatingActionButton,
        floatingActionButtonLocation: widget.floatingActionButtonLocation,
        backgroundColor: widget.backgroundColor,
        resizeToAvoidBottomInset: widget.resizeToAvoidBottomInset,
        loadingWidget: widget.loadingWidget,
        connectivityWidget: _buildConnectivityWidget(),
        builder: widget.builder,
      ),
    );
  }
}
