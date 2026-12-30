import 'package:flutter/widgets.dart';

import '../../logger/nano_logger.dart';

/// Marks a navigation started by a deep link.
class NanoDeepLink {
  /// Creates a [NanoDeepLink] to [uri], with the optional page [data].
  const NanoDeepLink(this.uri, {this.data, this.hasAccess});

  /// Reads [link], or returns `null` when it is not a valid address.
  static NanoDeepLink? tryParse(String link, {Object? data}) {
    try {
      final uri = Uri.parse(link);
      // Fails when a part of the address is not text, such as `%FF`.
      Uri.decodeFull('$uri');
      return NanoDeepLink(uri, data: data);
    } on FormatException {
      NanoLogger.debug(
        'The deep link is not a valid address and was ignored.',
        tag: 'NanoRouter',
      );
      return null;
    }
  }

  /// The address to open.
  final Uri uri;

  /// The arguments delivered to the page.
  final Object? data;

  /// Whether the guard that stopped this link lets the user in now.
  final bool Function(BuildContext context)? hasAccess;
}
