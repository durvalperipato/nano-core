import 'package:nano_core/nano_core.dart';
import '../../mocks/mock_models.dart';
import 'users_state.dart';

/// Controller managing the users list state and API requests.
class UsersController extends NanoController<UsersState> {
  /// The user search repository used to fetch and search data.
  final MockUserSearchRepository userRepository;

  /// Creates a new [UsersController] instance.
  UsersController({
    required this.userRepository,
    super.initialState = const UsersState(),
  });

  @override
  Future<void> init(String? id) async {
    await fetchUsers();
  }

  /// Fetches all users from the repository.
  Future<void> fetchUsers() => execute(
    userRepository.getAll,
    onSuccess: (result) => emitLoaded(UsersState(users: result.items)),
  );

  /// Searches users using the typed [MockUserFilter].
  ///
  /// It runs only when the user submits the text. A search on every keystroke
  /// must use a `NanoCommand`, which ignores the answers that arrive late.
  Future<void> searchUsers(String query) {
    final name = query.trim();
    return execute(
      () => userRepository.searchAll(
        MockUserFilter(name: name.isNotEmpty ? name : null),
      ),
      onSuccess: (result) => emitLoaded(UsersState(users: result.items)),
    );
  }
}
