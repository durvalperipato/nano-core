import 'package:material_ui/material_ui.dart';
import 'package:nano_core/nano_core.dart';
import '../../auth/auth_repository.dart';
import '../../mocks/mock_models.dart';
import '../../pages/login/login_page.dart';
import '../../pages/shell_demo/shell_demo_page.dart';
import '../../pages/showcase/showcase_page.dart';
import '../../pages/users/subpages/user_detail/user_detail_page.dart';
import '../../pages/users/users_page.dart';
import 'app_paths.dart';
import 'app_route_names.dart';

/// Central declarative router configuration for the example application.
final appRouter = NanoRouter(
  initialRoute: AppPaths.root,
  observers: [
    NanoRouteObserver(
      onRouteChange: (from, to, args) {
        debugPrint('🧭 [NanoRouteObserver] Navigated from: $from -> to: $to');
      },
    ),
  ],
  routes: [
    // Main showcase dashboard:
    NanoRoute(
      name: AppRouteNames.showcase,
      path: AppPaths.root,
      builder: (context, args) => const ShowcasePage(),
    ),

    // Users list with nested sub-routes:
    NanoRoute(
      name: AppRouteNames.users,
      path: AppPaths.users,
      builder: (context, args) => const UsersPage(),
      routes: [
        // Sub-route: /users/detail with automatic generic typing:
        NanoDetailsRoute<MockUser>(
          name: AppRouteNames.userDetail,
          builder: (context, user) => UserDetailPage(user: user),
        ),
        // Dynamic Deep-Link route: /users/:id with path and query parameters:
        NanoRoute(
          path: '/:id',
          builder: (context, args) {
            final id = args.pathParam('id') ?? '0';
            final tab = args.queryParam('tab') ?? 'overview';
            return UserDetailPage(
              user: MockUser(
                id: id,
                name: 'User #$id (Deep-Linked)',
                email: 'user$id@nanodevs.com',
                role: 'Param tab: $tab',
              ),
            );
          },
        ),
      ],
    ),

    // Public authentication page:
    NanoRoute(
      name: AppRouteNames.login,
      path: AppPaths.login,
      builder: (context, args) => const LoginPage(),
    ),

    // Protected area with route guard wrapping admin routes:
    NanoProtectedRoute(
      // null while the user is being checked: the deep link waits.
      hasAccess: (context, args) => GetIt.I<AuthRepository>().isSignedIn,
      redirectTo: AppRouteNames.login,
      routes: [
        NanoGroupRoute(
          path: AppPaths.admin,
          routes: [
            NanoRoute(
              name: AppRouteNames.admin,
              path: AppPaths.panel,
              builder: (context, args) => Scaffold(
                appBar: AppBar(title: const Text('Admin Panel')),
                body: const Center(child: Text('Admin Secret Area')),
              ),
            ),
          ],
        ),
      ],
    ),

    // Shell scaffold demo interactive page:
    NanoRoute(
      name: AppRouteNames.shellDemo,
      path: AppPaths.shellDemo,
      builder: (context, args) => const ShellDemoPage(),
    ),

    // Alias redirect route:
    NanoRedirectRoute(path: AppPaths.home, redirectTo: AppRouteNames.showcase),
  ],
);
