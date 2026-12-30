import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nano_core/nano_core.dart';

void main() {
  group('NanoPaginatedListView error state', () {
    late NanoPaginator<String> paginator;

    setUp(() {
      paginator = NanoPaginator<String>(
        fetcher: (_) async => throw StateError('connection to 10.0.3.7'),
      );
    });

    Future<void> pumpFailedList(
      WidgetTester tester, {
      Widget Function(BuildContext context, Object error)? errorBuilder,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NanoPaginatedListView<String>(
              paginator: paginator,
              errorBuilder: errorBuilder,
              itemBuilder: (_, item, _) => Text(item),
            ),
          ),
        ),
      );
      await paginator.refresh();
      await tester.pumpAndSettle();
    }

    testWidgets('the default view does not show the raw error', (tester) async {
      await pumpFailedList(tester);

      expect(find.text('Failed to load.'), findsOneWidget);
      expect(find.textContaining('10.0.3.7'), findsNothing);
    });

    testWidgets('errorBuilder receives the original error', (tester) async {
      Object? received;

      await pumpFailedList(
        tester,
        errorBuilder: (_, error) {
          received = error;
          return const Text('Custom error');
        },
      );

      expect(find.text('Custom error'), findsOneWidget);
      expect(received, isA<StateError>());
    });
  });
}
