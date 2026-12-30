import 'dart:async';
import 'package:nano_core/nano_core.dart';
import '../../mocks/mock_api.dart';
import '../../mocks/mock_models.dart';
import 'showcase_messages.dart';
import 'showcase_state.dart';

/// Controller managing state, commands, and mock async operations for Showcase.
class ShowcaseController extends NanoController<ShowcaseState> {
  /// User repository for fetching user data.
  final MockUserRepository userRepository;

  /// Local Command to fetch a User.
  late final fetchUserCommand = nanoCommand0<MockUser?>(() => userRepository.getById('1'));

  /// Local Command to fetch a list of Companies.
  late final fetchCompaniesCommand = nanoCommand0<List<MockCompany>>(MockApi.fetchCompanies);

  /// Creates a new [ShowcaseController] instance.
  ShowcaseController({
    required this.userRepository,
    super.initialState = const ShowcaseState(),
  });

  @override
  Future<void> init(String? id) async {}

  /// Simulates an async operation returning success.
  Future<void> simulateSuccess() async {
    unawaited(
      execute(() async {
        await Future.delayed(const Duration(milliseconds: 1500));
        return const ShowcaseState(
          message: 'Dashboard analytics updated successfully!',
        );
      }, onSuccess: emitLoaded),
    );
  }

  /// Simulates an async operation returning a warning state.
  Future<void> simulateWarning() async {
    emit(state.toLoading());
    await Future.delayed(const Duration(milliseconds: 1200));
    emit(state.toWarning(key: ShowcaseMessages.warningRateLimit));
  }

  /// Simulates an async operation returning an error.
  Future<void> simulateError() async {
    emit(state.toLoading());
    await Future.delayed(const Duration(milliseconds: 1200));
    emit(state.toError(key: ShowcaseMessages.errorBackend));
  }

  /// Triggers a global fetch which updates the controller state,
  /// causing the NanoScaffold to show the NanoLoadingOverlay in the center.
  Future<void> simulateGlobalFetch() async {
    unawaited(
      execute(() async {
        final result = await userRepository.getAll();
        return ShowcaseState(
          users: result.items,
          message:
              'Global Data Fetched: ${result.length} users from NanoRepository',
        );
      }, onSuccess: emitLoaded),
    );
  }

  /// Resets controller state to initial.
  void resetState() {
    emitInitial(data: const ShowcaseState());
  }
}
