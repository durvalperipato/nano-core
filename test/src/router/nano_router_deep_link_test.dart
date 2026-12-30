import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nano_core/nano_core.dart';

/// `null` while the user is being checked.
bool? _hasAccess;

NanoRoute _page(String path, String text) =>
    NanoRoute(path: path, builder: (_, _) => Text(text));

NanoRouter _router() => NanoRouter(
  routes: [
    _page('/', 'opening'),
    _page('/login', 'login'),
    _page('/help', 'help'),
    _page('/no-access', 'no access'),
    NanoProtectedRoute(
      redirectTo: '/login',
      hasAccess: (_, _) => _hasAccess,
      routes: [
        _page('/orders', 'orders'),
        NanoRoute(
          path: '/orders/:id',
          builder: (_, args) => Text(
            [
              'order ${args.pathParam('id')}',
              ?args.queryParam('note'),
              if (args.data case final String data) data,
            ].join(' '),
          ),
        ),
        NanoProtectedRoute(
          redirectTo: '/no-access',
          hasAccess: (_, _) => false,
          routes: [_page('/reports', 'reports')],
        ),
      ],
    ),
  ],
);

String _visibleText() => find
    .byType(Text)
    .hitTestable()
    .evaluate()
    .map((element) => (element.widget as Text).data)
    .join(', ');

int _copiesOf(String text) =>
    find.text(text, skipOffstage: false).evaluate().length;

extension on WidgetTester {
  Future<void> openApp([String link = '/']) async {
    platformDispatcher.defaultRouteNameTestValue = link;
    addTearDown(platformDispatcher.clearAllTestValues);
    await pumpWidget(NanoApp(key: UniqueKey(), router: _router()));
    await pumpAndSettle();
  }

  Future<void> goTo(String path, {required bool? hasAccess}) async {
    _hasAccess = hasAccess;
    NanoRouter.toAndRemoveUntilNamed<void>(path).ignore();
    await pumpAndSettle();
  }

  Future<void> signIn() => goTo('/orders', hasAccess: true);

  Future<void> goToLogin() => goTo('/login', hasAccess: false);

  Future<void> openPush(String link, {Object? arguments}) async {
    NanoRouter.openDeepLink(link, arguments: arguments);
    await pumpAndSettle();
  }

  Future<void> openSystemLink(String link) async {
    await binding.handlePushRoute(link);
    await pumpAndSettle();
  }

  Future<void> goBack() async {
    NanoRouter.back<void>();
    await pumpAndSettle();
  }
}

void main() {
  setUp(() => _hasAccess = null);

  group('A link that opens the closed app', () {
    testWidgets('waits while the user is checked, above its parent page', (
      tester,
    ) async {
      await tester.openApp('/orders/1');
      expect(_visibleText(), 'opening');

      await tester.signIn();
      expect(_visibleText(), 'order 1');
      expect(_copiesOf('order 1'), 1);

      await tester.goBack();
      expect(_visibleText(), 'orders');
      expect(NanoRouter.navigatorKey.currentState!.canPop(), isFalse);
    });

    testWidgets('waits for the sign-in', (tester) async {
      await tester.openApp('/orders/1');
      await tester.goToLogin();
      expect(_visibleText(), 'login');

      await tester.signIn();
      expect(_visibleText(), 'order 1');
    });

    testWidgets('opens at once when the user is signed in', (tester) async {
      _hasAccess = true;
      await tester.openApp('/orders/1');

      expect(_visibleText(), 'order 1');
      expect(_copiesOf('order 1'), 1);
    });

    testWidgets('accepts the whole web address', (tester) async {
      await tester.openApp('https://app.test/orders/1?note=gift');
      await tester.signIn();
      expect(_visibleText(), 'order 1 gift');

      await tester.goBack();
      expect(_visibleText(), 'orders');
    });

    testWidgets('opens the first page once when it is the target', (
      tester,
    ) async {
      await tester.openApp('/orders');
      await tester.signIn();

      expect(_copiesOf('orders'), 1);
    });

    testWidgets('opens initialRoute when the address is invalid', (
      tester,
    ) async {
      await tester.openApp('/orders/%FF');
      expect(_visibleText(), 'opening');

      await tester.signIn();
      expect(_visibleText(), 'orders');
    });

    testWidgets('is dropped when an inner guard denies it', (tester) async {
      _hasAccess = true;
      await tester.openApp('/reports');
      expect(_visibleText(), 'no access');

      await tester.signIn();
      expect(_visibleText(), 'orders');
    });

    testWidgets('no link: nothing opens by itself', (tester) async {
      await tester.openApp();
      await tester.signIn();

      expect(_visibleText(), 'orders');
    });
  });

  group('NanoRouter.openDeepLink', () {
    testWidgets('keeps the link received before the first page', (
      tester,
    ) async {
      await tester.pumpWidget(const SizedBox());
      NanoRouter.openDeepLink('/orders/7', arguments: 'body');
      await tester.openApp();
      expect(_visibleText(), 'opening');

      await tester.signIn();
      expect(_visibleText(), 'order 7 body');
    });

    testWidgets('opens only once', (tester) async {
      await tester.openApp();
      await tester.signIn();
      await tester.openPush('/orders/7');
      expect(_visibleText(), 'order 7');

      await tester.goBack();
      await tester.signIn();
      expect(_visibleText(), 'orders');
    });

    testWidgets('waits for the sign-in with its arguments', (tester) async {
      await tester.openApp();
      await tester.goToLogin();
      await tester.openPush('/orders/7', arguments: 'body');
      expect(_visibleText(), 'login');

      await tester.signIn();
      expect(_visibleText(), 'order 7 body');
    });

    testWidgets('waits while the user is checked', (tester) async {
      await tester.openApp();
      await tester.openPush('/orders/7');
      expect(_visibleText(), 'opening');

      await tester.signIn();
      expect(_visibleText(), 'order 7');
    });

    testWidgets('opens a public page without waiting', (tester) async {
      await tester.openApp();
      await tester.goToLogin();
      await tester.openPush('/help');
      expect(_visibleText(), 'help');

      await tester.signIn();
      expect(_visibleText(), 'orders');
    });

    testWidgets('opens above a public page shown after the sign-in', (
      tester,
    ) async {
      await tester.openApp();
      await tester.goToLogin();
      await tester.openPush('/orders/7');

      await tester.goTo('/help', hasAccess: true);
      expect(_visibleText(), 'order 7');

      await tester.goBack();
      expect(_visibleText(), 'help');
    });

    testWidgets('closing a dialog does not open the waiting link', (
      tester,
    ) async {
      await tester.openApp();
      await tester.goToLogin();
      await tester.openPush('/orders/7');

      showDialog<void>(
        context: NanoRouter.navigatorKey.currentContext!,
        builder: (_) => const Text('dialog'),
      ).ignore();
      await tester.pumpAndSettle();
      _hasAccess = true;
      await tester.goBack();
      expect(_visibleText(), 'login');

      await tester.signIn();
      expect(_visibleText(), 'order 7');
    });

    testWidgets('ignores an invalid address', (tester) async {
      await tester.openApp();
      await tester.goToLogin();
      await tester.openPush('/orders/%FF');
      expect(_visibleText(), 'login');

      await tester.signIn();
      expect(_visibleText(), 'orders');
    });
  });

  group('A link that the system opens with the app running', () {
    for (final (link, page) in const [
      ('/orders/42', 'order 42'),
      ('https://app.test/orders/42', 'order 42'),
      ('/orders/a%2Fb', 'order a/b'),
      ('/orders/a%20b', 'order a b'),
      ('/orders/50%25', 'order 50%'),
      ('/orders/7?note=x%26y', 'order 7 x&y'),
      ('/orders/7#details', 'order 7'),
    ]) {
      testWidgets('$link opens once above the current page', (tester) async {
        await tester.openApp();
        await tester.signIn();
        await tester.openSystemLink(link);
        expect(_visibleText(), page);
        expect(_copiesOf(page), 1);

        await tester.goBack();
        expect(_visibleText(), 'orders');
      });

      testWidgets('$link waits for the sign-in', (tester) async {
        await tester.openApp();
        await tester.goToLogin();
        await tester.openSystemLink(link);
        expect(_visibleText(), 'login');

        await tester.signIn();
        expect(_visibleText(), page);
      });
    }

    testWidgets('an unknown address shows the not-found page', (tester) async {
      await tester.openApp();
      await tester.signIn();
      await tester.openSystemLink('/unknown/page');

      expect(_visibleText(), contains('404'));
    });

    testWidgets('a disposed app stops listening', (tester) async {
      await tester.openApp();
      await tester.signIn();
      await tester.pumpWidget(const SizedBox());
      await tester.openSystemLink('/orders/42');

      expect(tester.takeException(), isNull);
    });
  });
}
