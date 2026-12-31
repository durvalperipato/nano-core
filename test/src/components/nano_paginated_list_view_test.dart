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

  group('NanoPaginatedListView with items that do not fill the screen', () {
    late List<int> requested;
    late bool isOffline;
    late NanoPaginator<int> paginator;

    setUp(() {
      requested = [];
      isOffline = false;
      paginator = NanoPaginator<int>(
        fetcher: (pagination) {
          final page = (pagination as NanoOffsetPagination).page;
          requested.add(page);
          if (page == 2 && isOffline) throw StateError('offline');
          return NanoPaginatedResult(
            items: List.filled(5, page),
            hasNext: page < 9,
          );
        },
      );
    });

    Future<void> pumpList(WidgetTester tester, {required double height}) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = Size(400, height);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NanoPaginatedListView<int>(
              paginator: paginator,
              itemBuilder: (_, item, _) =>
                  SizedBox(height: 100, child: Text('$item')),
            ),
          ),
        ),
      );
      await paginator.loadFirstPage();
    }

    testWidgets('loads pages until the screen is full', (tester) async {
      await pumpList(tester, height: 1200);
      await tester.pumpAndSettle();

      expect(requested, [1, 2, 3]);
    });

    testWidgets('loads more when the screen grows', (tester) async {
      await pumpList(tester, height: 200);
      await tester.pumpAndSettle();
      expect(requested, [1]);

      tester.view.physicalSize = const Size(400, 1200);
      await tester.pumpAndSettle();
      expect(requested, [1, 2, 3]);
    });

    testWidgets('stops when a page fails and goes on after a refresh', (
      tester,
    ) async {
      isOffline = true;
      await pumpList(tester, height: 550);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(requested, [1, 2]);

      isOffline = false;
      await paginator.refresh();
      await tester.pumpAndSettle();
      expect(requested, [1, 2, 1, 2]);
    });

    testWidgets('pull-to-refresh works with few items', (tester) async {
      paginator = NanoPaginator<int>(
        fetcher: (_) {
          requested.add(1);
          return const NanoPaginatedResult(items: [1], hasNext: false);
        },
      );
      await pumpList(tester, height: 600);
      await tester.pumpAndSettle();

      await tester.fling(find.text('1'), const Offset(0, 300), 1000);
      await tester.pumpAndSettle();
      expect(requested, [1, 1]);
    });
  });
}
