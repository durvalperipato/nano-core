import 'package:material_ui/material_ui.dart';

/// Tells a page when the one opened above it closes. Each `NanoApp` has its
/// own.
class NanoPageObserver extends RouteObserver<PageRoute<dynamic>> {}

/// Calls [onReturnToPage] when the page opened above this one closes.
class NanoReturnListener extends StatefulWidget {
  /// Creates a [NanoReturnListener] around [child].
  const NanoReturnListener({
    required this.onReturnToPage,
    required this.child,
    super.key,
  });

  /// Called when the page opened above this one closes.
  final VoidCallback? onReturnToPage;

  /// The page content.
  final Widget child;

  @override
  State<NanoReturnListener> createState() => _NanoReturnListenerState();
}

class _NanoReturnListenerState extends State<NanoReturnListener>
    with RouteAware {
  NanoPageObserver? _observer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is! PageRoute<dynamic>) return;
    _observer = route.navigator?.widget.observers
        .whereType<NanoPageObserver>()
        .firstOrNull;
    _observer?.subscribe(this, route);
  }

  @override
  void dispose() {
    _observer?.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() => widget.onReturnToPage?.call();

  @override
  Widget build(BuildContext context) => widget.child;
}
