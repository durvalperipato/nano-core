import 'package:nano_core/nano_core.dart';
import 'user_session.dart';
import 'user_session_adapter.dart';

/// Signs the user in and keeps the session.
class AuthRepository extends NanoAuthRepository<UserSession> {
  /// Creates an [AuthRepository] instance.
  AuthRepository({
    required super.storage,
    super.client,
    this.adapter = const UserSessionAdapter(),
  });

  /// Adapter that reads the signed-in user.
  final UserSessionAdapter adapter;

  /// Signs in and loads the user.
  Future<void> signIn() async {
    final response = await client.post<Map<String, dynamic>>('/auth/login');
    final data = response.data;
    if (data == null) throw StateError('Empty payload on sign-in');
    saveToken(data['access_token'] as String);
    await restoreSession();
  }

  @override
  Future<UserSession?> fetchSession() async {
    final response = await client.get<Map<String, dynamic>>('/users/me');
    return adapter.fromMapOrNull(response.data);
  }
}
