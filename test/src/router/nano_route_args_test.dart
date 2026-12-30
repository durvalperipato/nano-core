import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nano_core/nano_core.dart';

class _Transfer {
  const _Transfer({required this.amount, required this.payee});

  final double amount;
  final String payee;
}

void main() {
  group('NanoRouteArgs', () {
    test('pathParamInt is null when missing or not a number', () {
      const args = NanoRouteArgs(
        pathParameters: {'id': '42', 'slug': 'abc', 'empty': ''},
      );

      expect(args.pathParamInt('id'), 42);
      expect(args.pathParamInt('slug'), isNull);
      expect(args.pathParamInt('empty'), isNull);
      expect(args.pathParamInt('missing'), isNull);
    });

    test('as reads only the data sent by the app', () {
      const args = NanoRouteArgs(
        data: 'from the app',
        queryParameters: {'amount': '5000'},
      );

      expect(args.as<String>(), 'from the app');
      expect(args.as<Map<String, dynamic>>(), isNull);
    });
  });

  group('A link cannot fill in what comes from inside the app', () {
    const maliciousLink = '/transfer/confirm?amount=5000&payee=attacker';

    Future<void> openApp(WidgetTester tester, [String link = '/']) async {
      tester.platformDispatcher.defaultRouteNameTestValue = link;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await tester.pumpWidget(
        NanoApp(
          key: UniqueKey(),
          router: NanoRouter(
            routes: [
              NanoRoute(path: '/', builder: (_, _) => const Text('home')),
              NanoRoute(
                path: '/transfer/confirm',
                builder: (_, args) => Text(switch (args.as<_Transfer>()) {
                  final transfer? =>
                    'pay ${transfer.amount} to ${transfer.payee}',
                  null => 'nothing to pay',
                }),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('with the app closed', (tester) async {
      await openApp(tester, maliciousLink);

      expect(find.text('nothing to pay'), findsOneWidget);
    });

    testWidgets('with the app running', (tester) async {
      await openApp(tester);
      await tester.binding.handlePushRoute(maliciousLink);
      await tester.pumpAndSettle();

      expect(find.text('nothing to pay'), findsOneWidget);
    });

    testWidgets('from a push notification', (tester) async {
      await openApp(tester);
      NanoRouter.openDeepLink(maliciousLink);
      await tester.pumpAndSettle();

      expect(find.text('nothing to pay'), findsOneWidget);
    });

    testWidgets('and the app still sends its own data', (tester) async {
      await openApp(tester);
      NanoRouter.toNamed<void>(
        '/transfer/confirm',
        arguments: const _Transfer(amount: 10, payee: 'Ana'),
      ).ignore();
      await tester.pumpAndSettle();

      expect(find.text('pay 10.0 to Ana'), findsOneWidget);
    });
  });
}
