import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nano_core/nano_core.dart';

class _ViewState extends NanoViewState {
  const _ViewState();

  @override
  List<Object?> get props => [];
}

class _MessageController extends NanoController<_ViewState> {
  _MessageController() : super(initialState: const _ViewState());

  @override
  Future<void> init(String? id) async {}
}

class _Key implements NanoMessageKey {
  const _Key(this.text);

  final String text;

  @override
  String Function(BuildContext) get message =>
      (_) => text;
}

void main() {
  group('NanoScaffold default messages', () {
    late _MessageController controller;

    setUp(() => controller = _MessageController());
    tearDown(() => controller.dispose());

    Future<void> pumpScaffold(WidgetTester tester) => tester.pumpWidget(
      MaterialApp(
        home: NanoScaffold<_ViewState, NanoMessageKey>(
          controller: controller,
          defaultErrorMessage: 'Default error',
          defaultWarningMessage: 'Default warning',
          builder: (_, _) => const SizedBox(),
        ),
      ),
    );

    /// Waits for the toast to close, so no timer is left pending.
    Future<void> closeToast(WidgetTester tester) =>
        tester.pump(const Duration(seconds: 6));

    testWidgets('an empty error text shows the default', (tester) async {
      await pumpScaffold(tester);

      controller.emitError(key: const _Key(' '));
      await tester.pump();

      expect(find.text('Default error'), findsOneWidget);
      await closeToast(tester);
    });

    testWidgets('an empty warning text shows the default', (tester) async {
      await pumpScaffold(tester);

      controller.emitWarning(key: const _Key(''));
      await tester.pump();

      expect(find.text('Default warning'), findsOneWidget);
      await closeToast(tester);
    });

    testWidgets('a filled text is shown instead of the default', (
      tester,
    ) async {
      await pumpScaffold(tester);

      controller.emitError(key: const _Key('Card expired'));
      await tester.pump();

      expect(find.text('Card expired'), findsOneWidget);
      expect(find.text('Default error'), findsNothing);
      await closeToast(tester);
    });
  });
}
