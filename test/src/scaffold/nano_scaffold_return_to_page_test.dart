import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nano_core/nano_core.dart';

int _refreshes = 0;
int _builds = 0;

class _OrdersState extends NanoViewState {
  const _OrdersState();

  @override
  List<Object?> get props => [];
}

class _OrdersController extends NanoController<_OrdersState> {
  _OrdersController() : super(initialState: const _OrdersState());

  @override
  Future<void> init(String? id) async {}

  Future<void> refresh() async => _refreshes++;
}

class _OrdersInjections extends NanoInjections {
  const _OrdersInjections({required super.scope});

  @override
  void binds(GetIt i) => i.registerFactory(_OrdersController.new);
}

class _OrdersPage extends StatefulWidget {
  const _OrdersPage({this.scope = 'orders'});

  final String scope;

  @override
  State<_OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends NanoStatePage<_OrdersPage, _OrdersController> {
  @override
  NanoInjections get injections => _OrdersInjections(scope: widget.scope);

  @override
  Widget build(BuildContext context) =>
      NanoScaffold<_OrdersState, NanoMessageKey>(
        controller: controller,
        onReturnToPage: controller.refresh,
        builder: (context, state) {
          _builds++;
          return const Text('orders');
        },
      );
}

enum _Tab { orders, favorites }

NanoRouter _router() => NanoRouter(
  routes: [
    NanoRoute(path: '/', builder: (_, _) => const _OrdersPage()),
    NanoRoute(path: '/details', builder: (_, _) => const Text('details')),
    NanoRoute(path: '/other', builder: (_, _) => const Text('other')),
    NanoAnimatedRoute(
      path: '/animated',
      transitionBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
      builder: (_, _) => const Text('animated'),
    ),
  ],
);

extension on WidgetTester {
  Future<void> openApp([Widget? app]) async {
    await pumpWidget(app ?? NanoApp(key: UniqueKey(), router: _router()));
    await pumpAndSettle();
    _refreshes = 0;
    _builds = 0;
  }

  Future<void> openPage(String path) async {
    NanoRouter.toNamed<void>(path).ignore();
    await pumpAndSettle();
  }

  Future<void> goBack() async {
    NanoRouter.back<void>();
    await pumpAndSettle();
  }
}

void main() {
  group('NanoScaffold.onReturnToPage', () {
    final openers = <String, void Function(WidgetTester tester)>{
      'a tap': (_) => NanoRouter.toNamed<void>('/details').ignore(),
      'the controller': (tester) => tester
          .state<_OrdersPageState>(find.byType(_OrdersPage))
          .controller
          .emitNavigation('/details'),
      'a deep link': (_) => NanoRouter.openDeepLink('/details'),
      'an animated route': (_) =>
          NanoRouter.toNamed<void>('/animated').ignore(),
    };
    for (final MapEntry(key: opener, value: open) in openers.entries) {
      testWidgets('runs once after a page opened by $opener closes', (
        tester,
      ) async {
        await tester.openApp();
        open(tester);
        await tester.pumpAndSettle();
        expect(find.byType(_OrdersPage), findsNothing);
        expect(_refreshes, 0);

        await tester.goBack();
        expect(find.text('orders'), findsOneWidget);
        expect(_refreshes, 1);
      });
    }

    testWidgets('runs after the back button of the device', (tester) async {
      await tester.openApp();
      await tester.openPage('/details');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(_refreshes, 1);
    });

    testWidgets('runs once when the page above was replaced', (tester) async {
      await tester.openApp();
      await tester.openPage('/details');
      NanoRouter.toReplacementNamed<void, void>('/other').ignore();
      await tester.pumpAndSettle();
      expect(_refreshes, 0);

      await tester.goBack();
      expect(_refreshes, 1);
    });

    testWidgets('runs once when two pages close together', (tester) async {
      await tester.openApp();
      await tester.openPage('/details');
      await tester.openPage('/other');
      NanoRouter.navigatorKey.currentState!.popUntil((route) => route.isFirst);
      await tester.pumpAndSettle();

      expect(_refreshes, 1);
    });

    testWidgets('dialogs, bottom sheets and the background do not run it', (
      tester,
    ) async {
      await tester.openApp();
      final context = NanoRouter.navigatorKey.currentContext!;

      showDialog<void>(
        context: context,
        builder: (_) => const Text('dialog'),
      ).ignore();
      await tester.pumpAndSettle();
      await tester.goBack();

      showModalBottomSheet<void>(
        context: context,
        builder: (_) => const Text('sheet'),
      ).ignore();
      await tester.pumpAndSettle();
      await tester.goBack();

      for (final state in const [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();

      expect(_refreshes, 0);
      expect(_builds, 0);
    });

    testWidgets('opening and closing a page does not rebuild it', (
      tester,
    ) async {
      await tester.openApp();
      await tester.openPage('/details');
      await tester.goBack();

      expect(_builds, 0);
    });

    testWidgets('runs in every tab of a shell', (tester) async {
      late NanoShellController<_Tab, _Tab> shell;
      await tester.openApp(
        NanoApp(
          key: UniqueKey(),
          router: NanoRouter(
            initialRoute: '/home',
            routes: [
              NanoRoute(
                path: '/details',
                builder: (_, _) => const Text('details'),
              ),
            ],
            shells: [
              NanoShellRoute<_Tab, _Tab>(
                path: '/home',
                initialTab: _Tab.orders,
                builder: (_, controller, body) {
                  shell = controller;
                  return body;
                },
                tabs: [
                  for (final tab in _Tab.values)
                    NanoShellTab(
                      value: tab,
                      builder: (_) => _OrdersPage(scope: tab.name),
                    ),
                ],
              ),
            ],
          ),
        ),
      );

      shell.selectTab(_Tab.favorites);
      await tester.pumpAndSettle();
      expect(_refreshes, 0);

      await tester.openPage('/details');
      await tester.goBack();
      expect(_refreshes, 2);
    });

    testWidgets('keeps working after NanoApp rebuilds', (tester) async {
      final router = _router();
      await tester.openApp(NanoApp(router: router));
      await tester.openPage('/details');
      await tester.pumpWidget(
        NanoApp(router: router, themeMode: ThemeMode.dark),
      );
      await tester.pumpAndSettle();
      await tester.goBack();

      expect(_refreshes, 1);
    });

    testWidgets('each NanoApp tells only its own page', (tester) async {
      await tester.openApp(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              Expanded(
                child: NanoApp(home: _OrdersPage(scope: 'first')),
              ),
              Expanded(
                child: NanoApp(home: _OrdersPage(scope: 'second')),
              ),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(_OrdersPage), findsNWidgets(2));

      final navigator = Navigator.of(
        tester.element(find.byType(_OrdersPage).last),
      );
      navigator
          .push(MaterialPageRoute<void>(builder: (_) => const Text('details')))
          .ignore();
      await tester.pumpAndSettle();
      navigator.pop();
      await tester.pumpAndSettle();

      expect(_refreshes, 1);
    });
  });
}
