import 'package:flutter/widgets.dart';

/// The original [RouteSettings] plus the template that matched the URL (e.g.
/// `/product/:id`), so telemetry never needs the URL itself.
class NanoRouteSettings extends RouteSettings {
  /// Creates a copy of [settings] that also carries [template].
  NanoRouteSettings(RouteSettings settings, {required this.template})
    : super(name: settings.name, arguments: settings.arguments);

  /// The registered route path, or `/404` when no route matched.
  final String template;
}
