import 'dart:async';

import '../nano_auth_repository.dart';

/// Counts the sessions each [NanoAuthRepository] has ended, so a request can
/// tell whether the session it was sent with is still the current one.
abstract final class NanoAuthSessionCounter {
  static const Symbol _renewalZoneKey = #nanoAuthRenewal;
  static final Expando<int> _ended = Expando('nano_auth_ended_sessions');

  /// How many sessions [repository] has ended so far.
  static int endedBy(NanoAuthRepository<dynamic> repository) =>
      _ended[repository] ?? 0;

  /// Records that the current session of [repository] ended. A clear made by
  /// `refreshSession` itself is part of the renewal and does not count.
  static void end(NanoAuthRepository<dynamic> repository) {
    if (!isRenewing) _ended[repository] = endedBy(repository) + 1;
  }

  /// Whether the current code runs inside a renewal started by [renew].
  static bool get isRenewing => Zone.current[_renewalZoneKey] == true;

  /// Runs [NanoAuthRepository.refreshSession] marked as a renewal.
  static Future<bool> renew(NanoAuthRepository<dynamic> repository) =>
      runZoned(repository.refreshSession, zoneValues: {_renewalZoneKey: true});
}
