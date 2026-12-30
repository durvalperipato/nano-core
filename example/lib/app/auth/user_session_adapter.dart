import 'package:nano_core/nano_core.dart';
import 'user_session.dart';

/// Reads the [UserSession] sent by the server.
class UserSessionAdapter extends NanoReadAdapter<UserSession> {
  /// Creates a [UserSessionAdapter] instance.
  const UserSessionAdapter();

  @override
  UserSession fromMap(Map<String, dynamic> map) => UserSession(
    id: map['id'] as String,
    name: map['name'] as String,
    roles: (map['roles'] as List?)?.cast<String>().toSet(),
  );
}
