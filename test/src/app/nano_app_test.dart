import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nano_core/nano_core.dart';

void main() {
  group('NanoApp', () {
    testWidgets('renders home widget when router is not provided', (
      tester,
    ) async {
      await tester.pumpWidget(
        const NanoApp(home: Scaffold(body: Text('Direct Home Page'))),
      );

      expect(find.text('Direct Home Page'), findsOneWidget);
    });

    testWidgets('configures NanoRouter correctly when router is provided', (
      tester,
    ) async {
      final router = NanoRouter(
        initialRoute: '/initial',
        routes: [
          NanoRoute(
            path: '/initial',
            builder: (context, _) =>
                const Scaffold(body: Text('Router Initial View')),
          ),
        ],
      );

      await tester.pumpWidget(NanoApp(router: router));

      expect(find.text('Router Initial View'), findsOneWidget);
    });

    group('first pages', () {
      Future<void> pumpAt(
        WidgetTester tester,
        String initialRoute, {
        bool withRoot = false,
      }) async {
        final router = NanoRouter(
          initialRoute: initialRoute,
          routes: [
            if (withRoot)
              NanoRoute(path: '/', builder: (_, _) => const Text('Root')),
            NanoRoute(
              name: 'home',
              path: '/home',
              builder: (_, _) => const Text('Home'),
            ),
            NanoRoute(
              path: '/users/:id',
              builder: (_, args) => Text(
                'User ${args.pathParam('id')} ${args.queryParam('tab')}',
              ),
            ),
          ],
        );
        await tester.pumpWidget(NanoApp(router: router));
        await tester.pumpAndSettle();
      }

      bool canPop() => NanoRouter.navigatorKey.currentState!.canPop();

      Finder errorPages() => find.byType(NanoErrorPage, skipOffstage: false);

      for (final initialRoute in ['/home', 'home']) {
        testWidgets('"$initialRoute" opens alone when "/" has no route', (
          tester,
        ) async {
          await pumpAt(tester, initialRoute);

          expect(find.text('Home'), findsOneWidget);
          expect(errorPages(), findsNothing);
          expect(canPop(), isFalse);
        });
      }

      testWidgets('a deep link skips parents without a route', (tester) async {
        await pumpAt(tester, '/users/42?tab=a/b');

        expect(find.text('User 42 a/b'), findsOneWidget);
        expect(errorPages(), findsNothing);
        expect(canPop(), isFalse);
      });

      testWidgets('a deep link keeps a parent that has a route', (
        tester,
      ) async {
        await pumpAt(tester, '/users/42?tab=info', withRoot: true);
        expect(find.text('User 42 info'), findsOneWidget);
        expect(errorPages(), findsNothing);

        NanoRouter.back();
        await tester.pumpAndSettle();
        expect(find.text('Root'), findsOneWidget);
      });

      testWidgets('an unknown link still shows one error page', (tester) async {
        await pumpAt(tester, '/missing', withRoot: true);

        expect(errorPages(), findsOneWidget);
      });
    });
  });
}
