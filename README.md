# Nano Core

[![Pub Version](https://img.shields.io/pub/v/nano_core)](https://pub.dev/packages/nano_core)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![MCP Protocol](https://img.shields.io/badge/MCP-Protocol%20Ready-purple.svg)](https://github.com/durvalperipato/nano-core-mcp)
[![Buy Me A Coffee](https://img.shields.io/badge/Buy%20Me%20A%20Coffee-Donate-orange.svg?logo=buy-me-a-coffee)](https://buymeacoffee.com/nanodevs)
[![Status: Stable](https://img.shields.io/badge/Status-Stable-green.svg)](#)

A lightweight reactive architecture framework and design system toolkit for Flutter multiplatform applications.

---

## 🤖 AI-Powered Architecture & Remote MCP Server

`nano_core` comes with native support for the **Model Context Protocol (MCP)**, connecting your AI assistants directly to the framework's architecture, historical changelog matrix, and safety guardrails.

### ⚡ Architecture & Orchestration Flow

<p align="center">
  <img src="doc/assets/nano_mcp_architecture.png" alt="nano-core-mcp Architecture" width="100%" />
</p>

### 🌐 IDE Configuration (Zero-Install)

#### Option 1: Claude Desktop / Antigravity / VS Code (Universal HTTP Proxy)
```json
{
  "mcpServers": {
    "nano-core": {
      "command": "npx",
      "args": [
        "-y",
        "mcp-proxy",
        "https://api.nanodevs.com.br/mcp"
      ]
    }
  }
}
```

#### Option 2: Cursor IDE (Native Remote SSE)
```json
{
  "mcpServers": {
    "nano-core": {
      "url": "https://api.nanodevs.com.br/sse"
    }
  }
}
```

### 🎭 4 Specialized AI Personas

| Persona | Purpose |
|---|---|
| 🧙‍♂️ **Nano Architect** | Designs clean architecture blueprints, state models, form controllers (`NanoFormController`), and scaffolding. |
| 🛡️ **Nano Migration Master** | Calculates version migration paths, resolves breaking changes, and updates deprecated APIs safely. |
| 🔍 **Nano Reviewer** | Audits code for controller memory leaks, `NanoResult` error handling, and lint rules. |
| 🧪 **Nano QA** | Generates bulletproof unit and widget test suites with mocked dependencies. |

---

## Features

### 🧭 Navigation & Shell Routing

- 📱 [**NanoApp**](#4-declarative-routing-with-nanorouter-observers--nanoapp): Zero-boilerplate root application widget (auto-configures router, themes, and localizations).
- 🧭 **Declarative Routes ([`NanoRouteBase`](#4-declarative-routing-with-nanorouter-observers--nanoapp))**:
  - `NanoRoute`: Standard and dynamic URL-driven screen route (`:id`, `*wildcard`, query parameters).
  - `NanoAnimatedRoute`: Custom page transitions (fade, slide, scale, size).
  - `NanoGroupRoute`: Path-prefixed nested sub-routes.
  - `NanoDetailsRoute<Args>`: Strongly-typed arguments route with automatic path parameter extraction.
  - `NanoRouteGuard`: Polymorphic route guard base contract unifying synchronous and asynchronous protection.
  - `NanoProtectedRoute`: Synchronous access guard (sign-in or role) with conditional redirection.
  - `NanoBiometricProtectedRoute`: Asynchronous biometric authentication route guard.
  - `NanoRedirectRoute`: Declarative URL aliases and fallbacks.
- 🔗 [**Deep Links**](#deep-links-push-notifications--qr-codes): Links from the system, push notifications and QR codes that wait for the sign-in and then open.
- 🐚 **Persistent Multi-Tab Shell ([`NanoShellRoute`](#5-persistent-multi-tab-navigation-nanoshellroute--nanoshellscaffold))**:
  - `NanoShellScaffold`: Multi-tab layout with keep-alive tabs, drawers, and persistent FABs.
  - `NanoShellTab`: Primary tab (enum value and builder) kept alive by the shell.
  - `NanoShellSubView`: Modal-like contextual overlays without unmounting tabs.
- ⚡ [**Reactive Navigation Events**](#22-reactive-navigation-nanonavigationevent--nanonavigationmode): Decoupled one-shot transitions via `controller.emitNavigation()` with automated `NanoScaffold` resolution and interceptors.
- ↩️ [**Return to Page**](#refreshing-a-page-when-the-user-comes-back): `NanoScaffold(onReturnToPage:)` refreshes a page when the user comes back to it, even from a deep link.
- 🔭 [**NanoRouteObserver**](#4-declarative-routing-with-nanorouter-observers--nanoapp): Granular navigation observer for analytics, Datadog, breadcrumbs, and route lifecycle telemetry.

---

### ⚡ Reactive State Management & Architecture

- ⚡ [**NanoController & NanoState**](#2-view-state-controller--injections): Clean, reactive state management built on `ChangeNotifier` and `ListenableBuilder`.
- 📊 [**NanoViewState**](#2-view-state-controller--injections): Base class for structured, immutable, and equatable view/page state models.
- 🚀 **Reactive Page Scaffold & State Observers ([`NanoScaffold`](#11-universal-state-management-bloc-cubit-mobx-getx-signals))**:
  - `NanoScaffold`: Page layout supporting headers, mobile AppBars, drawers, footers, customizable FAB positioning, loading overlays, and toasts.
  - `NanoStateObservable`: Universal adapters for `NanoController`, BLoC, Cubit, MobX, and Signals.
- 🛠️ [**NanoCommand & NanoCommandBuilder**](#14-encapsulated-commands-nanocommand--nanocommandbuilder): Encapsulated async commands with automatic execution state tracking.
- 💉 **Dependency Injection ([`NanoInjections`](#16-dependency-injection-nanoinjections-async-binds--nanodefaultinjections))**:
  - `NanoInjections`: Scoped `GetIt` lifecycle bindings (supports both sync and async binds).
  - `NanoDefaultInjections`: Global framework services bootstrap (`client`, `storage`, `cache`).
  - `NanoStatePage`: Auto-binds injections to page lifecycle.

---

### 📦 Data Layer, HTTP & Smart Caching

- 🌐 **HTTP Client & Interceptors ([`NanoHttpClient`](#3-http-client-implementation-with-dio-optional))**:
  - Standardized generic contract for decoupled HTTP communication.
  - `NanoAuthInterceptor`: Automatic token injection, opt-in renewal on 401, and host allowlist.
  - `NanoHttpLogInterceptor`: Structured request/response console logging (bodies off by default, sensitive keys masked).
  - Helper extensions: `isSuccess`, `isClientError`, `isServerError`.
- 📦 **Repositories & Query Adapters ([`NanoRepository`](#6-type-safe-search-query-adapters--pagination-with-nanopaginator))**:
  - `NanoRepository`: Automated generic CRUD repository layer.
  - `NanoSearchRepository`: Type-safe search query serialization.
  - `NanoDataStrategy`: Pluggable response extractors (`raw`, `data`, `results`, `items`, `key`, `custom`).
- ⚡ [**NanoCache & Smart Caching**](#5-instantaneous-caching-0ms-latency--offline-fallback):
  - In-memory cache (`NanoMemoryCache`) with 0ms latency and TTL expiration.
  - Configurable policies: `cacheFirst`, `networkFirst`, `networkOnly`, `cacheOnly`.
  - Automatic cache invalidation on CRUD mutations.
- 📄 **Pagination Engine ([`NanoPaginator`](#4-automatic-infinite-scroll-mobile-or-page-navigation-bar-web))**:
  - Pluggable strategies: `NanoOffsetPagination` and `NanoCursorPagination`.
  - Reactive state coordinator for infinite lists or paged views.
- 🏷️ [**NanoEntity & NanoEquatable**](#1-domain-entity--adapter): Base domain entity with unique identity and value equality.

---

### 🛡️ Functional Safety & Reactive Forms

- 🛡️ [**NanoResult (Functional Results)**](#7-type-safe-functional-results-with-nanoresult):
  - Sealed class hierarchy (`NanoSuccess`, `NanoFailure`) with compile-time exhaustiveness.
  - Functional combinators: `fold()`, `map()`, and safe async execution with `runAsync()`.
- 📝 **Reactive Forms & Validation ([`NanoForm`](#8-reactive-forms-internationalized-validators--nanotextfield))**:
  - `NanoFormEntity` & `NanoFormState`: Strongly-typed form state models.
  - `NanoFormController`: Automated validation lifecycle, submit, and reset.
  - `NanoTextField`: Reactive text field with debouncing and error feedback.
  - `NanoValidator`: Offline-first validators (Core, Brazilian CPF/CNPJ, Credit Cards).

---

### 🎨 Design System & UI Components

- 📱 **Responsive Layout & Context Namespaces ([`NanoResponsiveLayout`](#18-responsive-layout--context-namespaces-nanoresponsivelayout-contextscreen--contexttheme))**:
  - `NanoResponsiveLayout`: Adaptive tree branching (`mobile`, `desktop`, `tablet`).
  - `NanoResponsiveLayout.flex`: Dynamic axis switching (`Row` on desktop/tablet, `Column` on mobile) configured via `NanoResponsiveFlexConfig` with cascading viewport overrides (`config`, `mobileConfig`, `tabletConfig`, `desktopConfig`).
  - `context.screen.*`: Viewport queries (`isMobile`, `isTablet`, `isDesktop`, `width`, `height`, `size`, `deviceType`) with `MediaQuery.sizeOf(context)` and 1-line `responsive<T>()`.
  - `context.theme.*`: Fast-path theme metrics (`data`, `colors`, `text`, `isDark`, `isLight`).
- ✨ **Skeleton & Shimmer Loading ([`NanoSkeleton`](#17-native-skeleton-loading--wave-shimmer-nanoskeleton--nanoshimmer) & [`NanoShimmer`](#17-native-skeleton-loading--wave-shimmer-nanoskeleton--nanoshimmer))**:
  - `NanoShimmer`: 100% native wave gradient animation with directional flow (`ltr`, `rtl`, `ttb`, `btt`).
  - Layout Presets: `NanoSkeleton.list()`, `NanoSkeleton.card()`, `NanoSkeleton.grid()`.
  - Geometric Primitives: `NanoSkeleton.box()`, `NanoSkeleton.circle()`, `NanoSkeleton.text()`.
  - Ghost Masking: `NanoSkeleton.mask(loading: child:)` silhouettes.
- 📄 **Pagination UI Widgets ([`NanoPaginatedListView`](#4-automatic-infinite-scroll-mobile-or-page-navigation-bar-web) & [`NanoPaginationBar`](#4-automatic-infinite-scroll-mobile-or-page-navigation-bar-web))**:
  - `NanoPaginatedListView`: Infinite scrolling with automatic skeleton loading.
  - `NanoPaginationBar`: Previous/next bar with page label and page size selector for Web and Desktop viewports.
- 🧩 **Feedback & Attribution Widgets**:
  - `NanoLoadingOverlay`: Blocking modal loading spinner overlay.
  - `NanoToast`: Notification toasts (`success`, `warning`, `error`).
  - `NanoPoweredBy`: Attribution widget with automatic platform version resolution.

---

### 🔐 Authentication, Biometrics, OAuth 2.0 & Security

- 🛡️ [**NanoBiometrics & Biometric Route Guards**](#19-cross-platform-biometric-authentication-nanobiometrics--nanobiometricprotectedroute): Zero-dependency cross-platform biometric contract (`isAvailable()`, `getAvailableTypes()`, `authenticate()`) with `NanoBiometricOptions`, `NanoBiometricType`, and declarative route gating (`NanoBiometricProtectedRoute`).
- 🔐 [**NanoOAuth & NanoPkce**](#8-modern-oauth-20--pkce-nanooauth--nanopkce): Zero-dependency OAuth 2.0 PKCE toolkit (RFC 7636) with built-in pure-Dart SHA-256 for secure authorization URLs, code challenge generation, token exchange payloads, and anti-CSRF callback parsing.
- 🔑 [**NanoAuthRepository**](#7-authentication--session-repository-nanoauthrepository): Token and session lifecycle management with symmetrical storage keys, automatic token storage, and the signed-in user with roles (`NanoUserSession`).

---

### 🪵 Observability, Diagnostics & Utilities

- 📅 [**NanoDateTimeExtension**](#20-universal-date--timestamp-utilities-nanodatetimeextension): Zero-dependency extension on `DateTime` providing universal Unix timestamps (`timestampSeconds`, `timestampMillis`), calendar day boundaries (`startOfDay`, `endOfDay`), and query predicates (`isToday`, `isSameDay`, `isBetween`).
- 🧩 [**Safe Collections & String Parsing**](#21-safe-collections--string-parsing-nanoiterableextension--nanostringextension): Zero-dependency extensions on `Iterable` (`firstWhereOrNull`), `Iterable<Enum>` (`byNameOrNull`), and `String?` (`toDateTimeOrNull`) for crash-free lookups and resilient ISO-8601 parsing.
- 📡 [**NanoTelemetry & Observers**](#10-telemetry--observability-nanotelemetry-nanoanalyticsobserver--nanocrashobserver): 100% decoupled telemetry architecture multiplexing analytics, anti-cardinality screen tracking, breadcrumbs, and error reporting to Firebase, Sentry, Datadog, or Mixpanel.
- 🪵 [**NanoLogger & NanoLogFilter**](#9-structured-logging-with-nanologger--nanologfilter): Granular structured console logger with ANSI styling, execution tracing, and category filtering (`NanoLogFilter`).
- 🌐 [**NanoConnectivity**](#13-reactive-connectivity--offline-handling): Reactive connectivity state, fed by the source your app chooses, with seamless `NanoScaffold(connectivityBuilder:)` integration.
- ⏱️ [**NanoDebouncer**](#12-debounced-search-inputs): Flexible async execution delay for search inputs, autocomplete, and live filters with native `NanoTextField(debounceDuration:)` support.
- 🖥️ [**NanoDeviceType & NanoEnvironment**](#9-environment--build-modes-nanoenvironment--nanoenv): Build mode detection, `ENV` name from `--dart-define`, and responsive viewport width detection.


## Getting Started

Add `nano_core` to your `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  nano_core: ^1.2.0
  material_ui: ^1.11.0
```

`nano_core` widgets use [`material_ui`](https://pub.dev/packages/material_ui), so import it instead of the deprecated `package:flutter/material.dart`: a `ThemeData` from the old library does not fit `NanoApp`.

## Quick Example

### 1. Domain Entity & Adapter
```dart
import 'package:nano_core/nano_core.dart';

class User extends NanoEntity<String> {
  final String name;
  const User({required super.id, required this.name});
}

class UserAdapter extends NanoAdapter<User> {
  const UserAdapter();

  @override
  User fromMap(Map<String, dynamic> map) => User(
    id: map['id'] as String,
    name: map['name'] as String,
  );

  @override
  Map<String, dynamic> toMap(User user) => {
    'id': user.id,
    'name': user.name,
  };
}

class UserRepository extends NanoRepository<User, String> {
  UserRepository({
    super.endpoint = '/users',
    super.adapter = const UserAdapter(),
    super.client,
  });
}

// Type-Safe Search with NanoSearchRepository:
class UserFilter {
  final String? role;
  final int page;
  const UserFilter({this.role, this.page = 1});
}

class UserFilterAdapter extends NanoWriteAdapter<UserFilter> {
  const UserFilterAdapter();

  @override
  Map<String, dynamic> toMap(UserFilter query) {
    return <String, dynamic>{}
        .add('page', query.page)
        .addIf('role', query.role);
  }
}

class UserSearchRepository
    extends NanoSearchRepository<User, String, UserFilter> {
  UserSearchRepository({
    super.endpoint = '/users',
    super.adapter = const UserAdapter(),
    super.queryAdapter = const UserFilterAdapter(),
    super.client,
  });
}

// Search with type-safe query parameters:
// final results = await userSearchRepository.searchAll(const UserFilter(role: 'admin'));
```

### 2. View State, Controller & Injections
```dart
import 'package:material_ui/material_ui.dart';
import 'package:nano_core/nano_core.dart';

// 1. Structured View State
class UsersState extends NanoViewState {
  final List<User> users;
  const UsersState({this.users = const []});

  @override
  List<Object?> get props => [users];
}

// 2. Reactive Controller
class MyController extends NanoController<UsersState> {
  final UserRepository repository;

  MyController({
    required this.repository,
    super.initialState = const UsersState(),
  });

  @override
  Future<void> init(String? id) async {
    await loadUsers();
  }

  // 🚀 Option A (Recommended): Clean async execution with `execute()`
  // Automatically emits Loading, handles try/catch, emits Error on failure, and triggers onSuccess!
  Future<void> loadUsers() async {
    await execute(
      () => repository.getAll(),
      onSuccess: (result) => emitLoaded(UsersState(users: result.items)),
      // onError: (error) => emitError(key: ...), // Optional: your own NanoMessageKey
    );
  }

  // 🛠️ Option B: Manual control with direct emit helpers & try/catch
  Future<void> loadUsersManual() async {
    emitLoading();
    try {
      final result = await repository.getAll();
      emitLoaded(UsersState(users: result.items));
    } catch (_) {
      emitError();
    }
  }

  // 💡 3 Flexible Ways to Emit State in NanoController:
  // 1. Direct Helper:  emitLoaded(myState), emitLoading(), emitSuccess(key: ...), emitError(key: ...), emitCustom(myPayload)
  // 2. Fluent State:   emit(state.toLoaded(myState)), emit(state.toLoading()), emit(state.toCustom(myPayload))
  // 3. Explicit Class: emit(LoadedState(myState)), emit(const LoadingState()), emit(CustomState(myPayload))
}

// 3. Page Injections Scope
class UsersInjections extends NanoInjections {
  const UsersInjections() : super(scope: 'users');

  @override
  void binds(GetIt i) {
    // 1. Register repository (its client comes from GetIt, registered at app startup):
    i.registerLazySingleton<UserRepository>(() => UserRepository());

    // 2. Register page controller:
    i.registerFactory<MyController>(
      () => MyController(repository: i<UserRepository>()),
    );
  }
}

// 4. Page with NanoStatePage & NanoScaffold
class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState
    extends NanoStatePage<UsersPage, MyController> {
  @override
  NanoInjections get injections => const UsersInjections();

  @override
  Widget build(BuildContext context) {
    return NanoScaffold<UsersState, NanoMessageKey>(
      controller: controller,
      defaultErrorMessage: 'An unexpected error occurred',
      header: (context, state) => AppBar(
        title: Text(
          state.data?.users.isNotEmpty == true
              ? 'Users (${state.data!.users.length})'
              : 'Users List',
        ),
      ),
      builder: (context, state) {
        final users = state.data?.users ?? [];
        return ListView.builder(
          itemCount: users.length,
          itemBuilder: (context, index) {
            return ListTile(
              title: Text(users[index].name),
            );
          },
        );
      },
    );
  }
}
```

### 3. HTTP Client Implementation with Dio (Optional)

`nano_core` remains 100% agnostic to third-party HTTP dependencies. To use **Dio** as your HTTP client, implement `NanoHttpClient` in your app:

```dart
import 'package:dio/dio.dart';
import 'package:nano_core/nano_core.dart';

class DioHttpClient extends NanoHttpClient {
  DioHttpClient(this._dio, {super.interceptors});

  final Dio _dio;

  @override
  Future<NanoHttpResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) => _send<T>('GET', path, null, queryParameters, headers);

  @override
  Future<NanoHttpResponse<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) => _send<T>('POST', path, data, queryParameters, headers);

  @override
  Future<NanoHttpResponse<T>> put<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) => _send<T>('PUT', path, data, queryParameters, headers);

  @override
  Future<NanoHttpResponse<T>> delete<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) => _send<T>('DELETE', path, data, queryParameters, headers);

  @override
  Future<NanoHttpResponse<T>> patch<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) => _send<T>('PATCH', path, data, queryParameters, headers);

  Future<NanoHttpResponse<T>> _send<T>(
    String method,
    String path,
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  ) => runInterceptors<T>(
    // Required: adds the token, writes the logs and recovers from a 401.
    NanoHttpRequest(
      method: method,
      url: path,
      headers: {...?headers},
      queryParameters: {...?queryParameters},
      body: data,
    ),
    (request) async {
      try {
        final result = await _dio.request<T>(
          request.url,
          data: request.body,
          queryParameters: request.queryParameters,
          options: Options(method: request.method, headers: request.headers),
        );
        return _toNano<T>(result, result.data);
      } on DioException catch (e, stackTrace) {
        final result = e.response;
        throw NanoHttpError(
          message: e.message ?? 'HTTP request failed',
          statusCode: result?.statusCode,
          request: request,
          response: result == null
              ? null
              : _toNano<dynamic>(result, result.data),
          error: e.error ?? e,
          stackTrace: stackTrace,
        );
      }
    },
  );

  NanoHttpResponse<T> _toNano<T>(Response<dynamic> result, T? data) =>
      NanoHttpResponse<T>(
        data: data,
        statusCode: result.statusCode,
        statusMessage: result.statusMessage,
        headers: {
          for (final MapEntry(:key, :value) in result.headers.map.entries)
            key: value.join(', '),
        },
      );
}
```

Register it with interceptors at app startup with `GetIt` / `NanoInjections`:

```dart
void main() {
  final client = DioHttpClient(Dio(BaseOptions(baseUrl: 'https://api.example.com')));
  
  // Bodies are not logged by default (logBody: false); passwords and tokens are masked:
  client.addInterceptor(const NanoHttpLogInterceptor());
  
  GetIt.I.registerLazySingleton<NanoHttpClient>(() => client);
  runApp(const MyApp());
}
```

### 4. Declarative Routing with NanoRouter, Observers & NanoApp

Define all application routes and analytics observers in a single declarative router file:

```dart
import 'package:flutter/foundation.dart';
import 'package:nano_core/nano_core.dart';

final appRouter = NanoRouter(
  initialRoute: '/', // Optional: defaults to '/'
  observers: [
    // 🔭 Sends screen views to your NanoTelemetry observers as route templates:
    NanoRouteObserver(
      trackArguments: false, // Arguments may hold personal data
      // from and to are the requested URLs, ids and query included: keep them out of analytics.
      onRouteChange: (from, to, args) {
        debugPrint('Navigated from: $from -> to: $to');
      },
    ),
  ],
  routes: [
    // Public dashboard route with smooth fade transition:
    NanoAnimatedRoute.fade(
      name: 'showcase',
      path: '/',
      builder: (context, args) => const ShowcasePage(),
    ),

    // Dynamic route matching with path parameter (:id) and query parameters (?tab=):
    NanoRoute(
      name: 'user_profile',
      path: '/users/:id',
      builder: (context, args) {
        final userId = args.pathParam('id');
        final tab = args.queryParam('tab') ?? 'overview';
        return UserProfilePage(userId: userId, tab: tab);
      },
    ),

    // Strongly-typed details route (extracts :id from the path if arguments are omitted;
    // use NanoRoute when you need the query string):
    NanoDetailsRoute<String>(
      name: 'product_detail',
      path: '/products/:id',
      builder: (context, productId) => ProductDetailPage(productId: productId),
    ),

    NanoRoute(
      name: 'login',
      path: '/login',
      builder: (context, args) => const LoginPage(),
    ),

    // Protected area: the outer guard asks for the sign-in, the inner one for a role:
    NanoProtectedRoute(
      hasAccess: (context, args) => GetIt.I<AuthRepository>().isSignedIn,
      redirectTo: 'login',
      routes: [
        NanoRoute(
          name: 'orders',
          path: '/orders',
          builder: (context, args) => const OrdersPage(),
        ),
        NanoRoute(
          path: '/orders/:id',
          builder: (context, args) => OrderPage(id: args.pathParam('id')),
        ),
        NanoProtectedRoute(
          hasAccess: (context, args) =>
              GetIt.I<AuthRepository>().session?.hasRole('admin') ?? false,
          redirectTo: 'orders',
          routes: [
            NanoGroupRoute(
              path: '/admin',
              routes: [
                NanoRoute(
                  name: 'admin',
                  path: '/panel',
                  builder: (context, args) => const AdminPage(),
                ),
              ],
            ),
          ],
        ),
      ],
    ),

    // Redirect / Alias route:
    NanoRedirectRoute(
      path: '/home',
      redirectTo: 'showcase',
    ),
  ],
);
```

Then plug it directly into `NanoApp` in `main.dart`:

```dart
void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return NanoApp(
      title: 'My Nano App',
      router: appRouter, // 🧭 Configures navigatorKey, initialRoute, and onGenerateRoute
      theme: AppTheme.darkTheme,
    );
  }
}
```

#### Navigating anywhere:
```dart
// Navigate by route name with in-memory arguments:
context.toNamed('product_detail', arguments: 'PROD-1024');

// Deep Linking with dynamic path parameters and query strings:
context.toNamed('/users/42?tab=reviews');

// Replace current screen:
context.toReplacementNamed('login');

// Pop screen:
context.back();
```

> [!IMPORTANT]
> Path and query values come from the URL, which any app or website can open: treat them as untrusted input. For a value that must come only from inside the app, such as the amount of a transfer, use `args.as<T>()`, which never looks at the URL.

#### Deep Links (Push Notifications & QR Codes)

A link may arrive before the app knows who the user is. The answer of `hasAccess` decides what happens to it:

- **`true`**: the page opens.
- **`false`**: the user goes to `redirectTo`. The link waits and opens after the sign-in.
- **`null`**: the user is still being checked. The page does not open, the first screen stays, and the link waits.

`AuthRepository.isSignedIn` already gives these three answers (see [NanoAuthRepository](#7-authentication--session-repository-nanoauthrepository)). The first page of the app checks the user and leaves, and the link opens above the page it goes to:

```dart
class OpeningController extends NanoController<OpeningState> {
  OpeningController({
    required this.authRepository,
    super.initialState = const OpeningState(),
  });

  final AuthRepository authRepository;

  @override
  Future<void> init(String? id) => openFirstPage();

  Future<void> openFirstPage() => execute(
    authRepository.restoreSession,
    onSuccess: (session) => emitNavigation(
      session != null ? AppRoutes.orders : AppRoutes.login,
      mode: .clearStack,
    ),
  );
}
```

Links that the system opens need no code, with the app closed or open. For a push notification or a QR code, call `openDeepLink` with the address, and let the page load its data by the id:

```dart
NanoRouter.openDeepLink('/orders/42');
```

- **Going back**: a link that opens the closed app has its parent pages below it (`/orders` under `/orders/42`).
- **Roles**: a link denied by an inner guard does not wait, because signing in again would not change the answer.
- **Invalid addresses**: they are ignored, and the app opens as usual.
- **First page**: it has to leave when the check ends, because a waiting link opens when the next page is shown.

### 5. Persistent Multi-Tab Navigation (NanoShellRoute & NanoShellScaffold)

Zero-dependency persistent shell scaffold managing multi-tab apps with preserved tab state (every tab is built when the shell opens), contextual sub-views (e.g. notifications/search overlays), dynamic floating action bars, and system back gesture interception (`enablePopScope`).

`nano_core` gives you the flexibility to choose between two elegant approaches:

#### Approach A: Declarative Shell in `NanoRouter` via `NanoShellRoute` (Recommended)
Register persistent shells cleanly in `NanoRouter` via `shells:` (or `routes:`), delegating layout to your page widget without leaking UI scaffolding into router tables:

```dart
enum AppTab { home, favorites, profile, settings }
enum AppSubView { searchOverlay }

final appRouter = NanoRouter(
  initialRoute: '/home',
  routes: [
    NanoRoute(path: '/login', builder: (_, __) => const LoginPage()),
  ],
  shells: [
    NanoShellRoute<AppTab, AppSubView>(
      path: '/home',
      name: 'home',
      initialTab: AppTab.home,
      builder: (context, controller, body) => HomePage(
        body: body,
        controller: controller,
      ),
      tabs: [
        NanoShellTab(value: AppTab.home, builder: (_) => const FeedPage()),
        NanoShellTab(value: AppTab.favorites, builder: (_) => const FavoritesPage()),
        NanoShellTab(value: AppTab.profile, builder: (_) => const ProfilePage()),
        NanoShellTab(value: AppTab.settings, builder: (_) => const SettingsPage()),
      ],
      subViews: [
        NanoShellSubView(
          id: AppSubView.searchOverlay,
          builder: (_) => const SearchOverlayPage(),
        ),
      ],
    ),
  ],
);
```

Where your `HomePage` is a clean, encapsulated widget:

```dart
class HomePage extends StatelessWidget {
  final Widget body;
  final NanoShellController<AppTab, AppSubView> controller;

  const HomePage({required this.body, required this.controller, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: controller.isShowingSubView
          ? null
          : MyFloatingNavBar(
              activeTab: controller.currentTab,
              onTabSelected: controller.selectTab,
            ),
      body: body,
    );
  }
}
```

#### Approach B: Modular Page Widget via `NanoShellScaffold`
Prefer building a standalone widget page? Use `NanoShellScaffold` directly:

```dart
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return NanoShellScaffold<AppTab, AppSubView>(
      initialTab: AppTab.home,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: (context, controller) {
        if (controller.isShowingSubView) return null;
        return MyFloatingNavBar(
          activeTab: controller.currentTab,
          onTabSelected: controller.selectTab,
        );
      },
      tabs: [
        NanoShellTab(value: AppTab.home, builder: (_) => const FeedPage()),
        NanoShellTab(value: AppTab.favorites, builder: (_) => const FavoritesPage()),
        NanoShellTab(value: AppTab.profile, builder: (_) => const ProfilePage()),
        NanoShellTab(value: AppTab.settings, builder: (_) => const SettingsPage()),
      ],
      subViews: [
        NanoShellSubView(
          id: AppSubView.searchOverlay,
          builder: (_) => const SearchOverlayPage(),
        ),
      ],
    );
  }
}
```

#### Fluid Shell Navigation anywhere via `BuildContext`:
```dart
// Switch primary tab fluidly:
context.shell.selectTab(AppTab.favorites);

// Open contextual sub-view:
context.shell.openSubView(AppSubView.searchOverlay);

// Close active sub-view:
context.shell.closeSubView();

// Check if a sub-view is open:
if (context.shell.isSubViewOpen()) { ... }

// Read active tab:
final currentTab = context.shell.currentTab<AppTab>();
```

#### Guarding Shell Routes with `NanoProtectedRoute`:
Because `NanoRoute` and `NanoShellRoute` extend `NanoRouteBase`, you can guard entire multi-tab shells directly with `NanoProtectedRoute`:

```dart
final appRouter = NanoRouter(
  routes: [
    // First screen: checks the user, then goes to '/home' or '/login':
    NanoRoute(path: '/', builder: (_, __) => const OpeningPage()),
    NanoRoute(path: '/login', builder: (_, __) => const LoginPage()),

    // Guards the persistent shell and all its tabs:
    NanoProtectedRoute(
      hasAccess: (context, args) => GetIt.I<AuthRepository>().isSignedIn,
      redirectTo: '/login',
      routes: [
        NanoShellRoute<AppTab, AppSubView>(
          path: '/home',
          builder: (context, controller, body) => HomePage(
            body: body,
            controller: controller,
          ),
          tabs: [
            NanoShellTab(value: AppTab.home, builder: (_) => const FeedPage()),
            NanoShellTab(value: AppTab.profile, builder: (_) => const ProfilePage()),
          ],
        ),
      ],
    ),
  ],
);
```

### 6. Type-Safe Search, Query Adapters & Pagination with NanoPaginator

Handle URL query parameter serialization, pagination strategies, and infinite scroll lists with zero boilerplate:

#### 1. Define Typed Filter and Adapter
```dart
class UserFilter {
  final String? name;
  final String? role;
  const UserFilter({this.name, this.role});
}

class UserFilterAdapter extends NanoWriteAdapter<UserFilter> {
  const UserFilterAdapter();

  @override
  Map<String, dynamic> toMap(UserFilter query) {
    return <String, dynamic>{}
        .addIf('name', query.name)
        .addIf('role', query.role, condition: query.role != 'all');
  }
}
```

#### 2. Create Search Repository with Response Strategy
```dart
class UserSearchRepository extends NanoSearchRepository<User, String, UserFilter> {
  UserSearchRepository({
    super.endpoint = '/users',
    super.adapter = const UserAdapter(),
    super.queryAdapter = const UserFilterAdapter(),
    super.dataStrategy = const NanoDataStrategy.data(), // JSON:API 'data' envelope
    super.client,
  });
}

// Fetch all with filters & pagination (returns NanoPaginatedResult<User>):
// final result = await searchRepository.searchAll(const UserFilter(name: 'Alex'));
// print(result.items);       // List<User>
// print(result.totalCount);  // 150 (if reported by API)
// print(result.currentPage); // 1
// print(result.hasNext);     // true
```

#### 3. Response Extraction Strategies (NanoDataStrategy)
Adapt to any backend REST standard with dedicated extraction strategies:

```dart
// 1. Un-enveloped Raw Arrays (GitHub, FastAPI, Go):
const NanoDataStrategy.raw()

// 2. JSON:API / Laravel / JSend Envelope {"data": [...], "meta": {...}}:
const NanoDataStrategy.data()

// 3. Django REST Framework {"results": [...], "count": 100, "next": "..."}:
const NanoDataStrategy.results()

// 4. Google Cloud APIs {"items": [...], "totalResults": 100}:
const NanoDataStrategy.items()

// 5. Custom Envelope Key {"events": [...]}:
const NanoDataStrategy.key('events')

// 6. Custom Transformation:
NanoDataStrategy.custom(
  listExtractor: (json) => json['payload']['records'],
  metaExtractor: (json, headers) => NanoPaginationMeta(
    totalCount: json['payload']['total'],
  ),
)
```

#### 4. Automatic Infinite Scroll (Mobile) or Page Navigation Bar (Web)
```dart
// In Controller:
late final paginator = NanoPaginator<User>(
  fetcher: (pagination) => userRepository.getAll(pagination: pagination),
);

// The first page is not loaded automatically:
@override
Future<void> init(String? id) => paginator.loadFirstPage();

@override
void dispose() {
  paginator.dispose();
  super.dispose();
}

// Option A: Mobile Infinite Scroll:
NanoPaginatedListView<User>(
  paginator: controller.paginator,
  itemBuilder: (context, user, index) => ListTile(title: Text(user.name)),
);

// Option B: Web / Desktop Navigation Bar (shows one page at a time):
NanoPaginationBar(
  paginator: controller.paginator,
  showPageSizeSelector: true,
  availablePageSizes: const [5, 10, 20, 50],
);
```

#### 5. Instantaneous Caching (0ms latency & Offline fallback)
Works seamlessly across **Web, iOS, Android, macOS, Windows, and Linux**:

```dart
// 1. Configure in-memory cache globally at startup:
NanoDefaultInjections.init(
  i,
  client: DioHttpClient(Dio()),
  cache: NanoMemoryCache(defaultTtl: const Duration(minutes: 5)),
);

// 2. Fetch using cache-first (instant response on subsequent visits):
final users = await userRepository.getAll(cachePolicy: NanoCachePolicy.cacheFirst);

// 3. Force network update during pull-to-refresh:
final freshUsers = await userRepository.getAll(cachePolicy: NanoCachePolicy.networkOnly);
```

#### 6. Customizing Specific Endpoints (Overrides)

By default, `NanoRepository` constructs standard REST paths (`$endpoint`, `$endpoint/$id`, `$endpoint/${entity.id}`). You can selectively override individual operation endpoints without repeating the base URL:

```dart
class UserRepository extends NanoRepository<User, String> {
  UserRepository({super.client})
      : super(
          endpoint: '/users',
          adapter: const UserAdapter(),
        );

  // Custom update path:
  @override
  String endpointUpdate(User entity) => '$endpoint/profile';

  // Custom detail path (default paths encode the id, so encode it here too):
  @override
  String endpointGetById(String id) =>
      '$endpoint/details/${Uri.encodeComponent(id)}';

  // Custom creation path:
  @override
  String endpointCreate(User entity) => '$endpoint/register';
}
```

#### 7. Authentication & Session Repository (NanoAuthRepository)

Standardized base repository for authentication, token persistence via `NanoStorage`, the signed-in user, and automatic `GetIt` client resolution. Tokens are credentials: `storage` is required, and must be encrypted at rest:

```dart
// The signed-in user. NanoUserSession brings the roles:
class UserSession extends NanoUserSession {
  const UserSession({required this.id, required this.name, super.roles});

  final String id;
  final String name;

  @override
  List<Object?> get props => [...super.props, id, name];
}

class UserSessionAdapter extends NanoReadAdapter<UserSession> {
  const UserSessionAdapter();

  @override
  UserSession fromMap(Map<String, dynamic> map) => UserSession(
    id: map['id'] as String,
    name: map['name'] as String,
    roles: (map['roles'] as List?)?.cast<String>().toSet(),
  );
}

class AuthRepository extends NanoAuthRepository<UserSession> {
  AuthRepository({required super.storage, super.client});

  Future<bool> signInWithEmail(String email, String password) async {
    final response = await client.post<Map<String, dynamic>>(
      '/api/v4/auth/login',
      data: {'email': email, 'password': password},
    );
    if (response.isSuccess && response.data != null) {
      saveToken(response.data!['token'], refreshToken: response.data!['refresh_token']);
      await restoreSession(); // loads and keeps the signed-in user
      return true;
    }
    return false;
  }

  // Optional: how to renew the access token. It never runs on its own: see NanoAuthInterceptor below.
  @override
  Future<bool> refreshSession() async {
    if (refreshToken == null) return false;
    final response = await client.post<Map<String, dynamic>>(
      '/api/v4/auth/token',
      data: NanoOAuth.buildRefreshTokenBody(refreshToken: refreshToken!),
    );
    if (response.isSuccess && response.data != null) {
      saveToken(response.data!['token'], refreshToken: response.data!['refresh_token']);
      return true;
    }
    return false;
  }

  // Asks the server for the signed-in user. Never call it: restoreSession() does, and keeps the answer.
  @override
  Future<UserSession?> fetchSession() async {
    final response = await client.get<Map<String, dynamic>>('/api/v4/user/me');
    return const UserSessionAdapter().fromMapOrNull(response.data);
  }
}
```

Load the user when the app opens, then read it anywhere:

```dart
await authRepository.restoreSession();

final name = authRepository.session?.name; // null when nobody is signed in
final canApprove = authRepository.session?.hasRole('order-approver') ?? false; // also hasAllRoles and hasAnyRoles

// true, false, or null while a stored token was not checked yet:
final isSignedIn = authRepository.isSignedIn;
```

- **Roles**: they only hide screens and buttons. The server must block the action.
- **Sign-out**: `clearSession()` also forgets the user. An answer that arrives after the sign-out is dropped, so one user never appears for the next.

Connect the repository to your HTTP client with `NanoAuthInterceptor`, which adds the token to each request and handles 401 responses:

```dart
NanoAuthInterceptor(
  // Or authRepositoryProvider: () => i<AuthRepository>(), when the client is created first:
  authRepository: authRepository,
  // Opt-in: a 401 calls refreshSession() once and sends the failed request again:
  refreshOnUnauthorized: true,
  // URLs containing these get no token and never trigger a renewal:
  excludePaths: const ['/auth/login', '/auth/token'],
  // Paths like '/orders' always get the token. Full addresses only when their host is here:
  allowedHosts: const ['api.example.com'],
  // Runs once per session ended by a 401:
  onUnauthorized: () => NanoRouter.toAndRemoveUntilNamed('login'),
)
```

- **Always pass the repository**: `const NanoAuthInterceptor()` only finds one registered as `NanoAuthRepository<dynamic>`. If you registered your own type (e.g. `AuthRepository`), requests go out without a token, and a warning is logged once.
- **Session end**: a 401 clears the session, unless `refreshOnUnauthorized` renews it. When the server fails or there is no connection during the renewal, the user stays signed in. With that option on, never call `refreshSession()` yourself.
- **Cache**: `clearSession()` also empties the `NanoCache` registered in `GetIt`. Clear a cache passed straight to a repository yourself on logout.

#### 8. Modern OAuth 2.0 & PKCE (NanoOAuth & NanoPkce)

Execute cryptographically secure OAuth 2.0 and OpenID Connect authorization flows (Discord, Google, Apple, GitHub, Auth0, Supabase) with built-in RFC 7636 PKCE, anti-CSRF state, and zero external dependencies:

```dart
// 1. Generate a secure PKCE challenge pair + CSRF state token:
final pkce = NanoPkce.generate(
  method: NanoPkceMethod.s256,
  includeNonce: true, // OIDC (Apple, Google): must match the `nonce` claim of the ID token
);

// 2. Build the provider's authorization URI:
final authorizationUri = NanoOAuth.buildAuthorizationUri(
  authorizationEndpoint: 'https://discord.com/api/oauth2/authorize',
  clientId: '123456789',
  redirectUri: 'myapp://oauth/callback',
  scopes: ['identify', 'email'],
  pkce: pkce,
);

// 3. Open browser/WebAuth and parse the callback redirect:
final callbackUrl = await FlutterWebAuth2.authenticate(
  url: authorizationUri.toString(),
  callbackUrlScheme: 'myapp',
);

final callback = NanoOAuthCallback.fromUrl(callbackUrl);
if (!callback.isSuccess || !callback.isValidState(pkce.state)) {
  throw Exception('OAuth verification failed or CSRF state mismatch.');
}

// 4. Exchange authorization code for access/refresh tokens:
final tokenResponse = await dio.post(
  'https://discord.com/api/oauth2/token',
  data: NanoOAuth.buildAuthorizationCodeBody(
    clientId: '123456789',
    code: callback.code!,
    redirectUri: 'myapp://oauth/callback',
    codeVerifier: pkce.codeVerifier,
  ),
  options: Options(headers: {'Content-Type': 'application/x-www-form-urlencoded'}),
);
```

`NanoPkce.generate` throws a `RangeError` for a `verifierEntropy` outside 32 to 96 bytes, or a `stateEntropy` or `nonceEntropy` below 16. In `buildAuthorizationUri`, `extraParameters` never replaces `state`, the PKCE challenge, or any other argument.

#### 9. Environment & Build Modes (NanoEnvironment / NanoEnv)

Detect development vs production builds and read `--dart-define` variables:

```dart
// Automatic compile-time environment detection:
final isProduction = NanoEnvironment.isProduction; // true in release builds
final isDevelopment = NanoEnvironment.isDevelopment; // true in debug/development builds

// Environment name from --dart-define=ENV=staging:
final envName = NanoEnv.currentEnvName; // NanoEnv is a short alias of NanoEnvironment

// Other --dart-define values need Dart's own const constructors:
const apiUrl = String.fromEnvironment('API_URL', defaultValue: 'https://api.example.com');
const analyticsEnabled = bool.fromEnvironment('FEATURE_ANALYTICS', defaultValue: true);
const timeoutSec = int.fromEnvironment('TIMEOUT_SECONDS', defaultValue: 30);
```

#### 10. Durable Storage vs Expiring Cache (NanoStorage & NanoCache)

- **`NanoStorage`**: Ideal for permanent key-value persistence without TTL (e.g. preferences and user flags via `SharedPreferences`). Auth tokens are credentials: keep them in a separate `NanoStorage` encrypted at rest, never in `SharedPreferences`.
- **`NanoCache`**: Ideal for volatile HTTP response caching with TTL expiration policies (e.g. `Hive` or `NanoMemoryCache`).

<details>
<summary><b>💾 Custom Storage Implementation (e.g., SharedPreferences)</b></summary>

```dart
import 'package:nano_core/nano_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefsStorage implements NanoStorage {
  final SharedPreferences prefs;
  const SharedPrefsStorage(this.prefs);

  @override
  T? get<T>(String key) => prefs.get(key) as T?;

  @override
  void set<T>(String key, T value) {
    if (value is String) prefs.setString(key, value);
    if (value is bool) prefs.setBool(key, value);
    if (value is int) prefs.setInt(key, value);
    if (value is double) prefs.setDouble(key, value);
  }

  @override
  void delete(String key) => prefs.remove(key);

  @override
  void clear({String? prefix}) {
    for (final k in prefs.getKeys()) {
      if (prefix == null || k.startsWith(prefix)) prefs.remove(k);
    }
  }

  @override
  bool has(String key) => prefs.containsKey(key);
}
```
</details>

<details>
<summary><b>⚡ Custom Persistent Cache (e.g., Hive / LocalStorage)</b></summary>

You can persist cached data across app restarts by implementing `NanoCache`. `SharedPreferences` is not encrypted: keep responses with personal data out of it.

```dart
import 'dart:convert';
import 'package:nano_core/nano_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefsCache implements NanoCache {
  final SharedPreferences prefs;
  const SharedPrefsCache(this.prefs);

  // Keeps preferences safe: NanoAuthRepository.clearSession() calls clear().
  static const _prefix = 'cache:';

  @override
  T? get<T>(String key) {
    final raw = prefs.getString('$_prefix$key');
    if (raw == null) return null;
    final entry = jsonDecode(raw) as Map<String, dynamic>;
    final expiresAt = entry['expiresAt'] as int?;
    if (expiresAt != null && DateTime.now().millisecondsSinceEpoch >= expiresAt) {
      delete(key);
      return null;
    }
    return entry['value'] as T?;
  }

  @override
  void set<T>(String key, T value, {Duration? ttl}) {
    final expiresAt = ttl == null
        ? null
        : DateTime.now().add(ttl).millisecondsSinceEpoch;
    prefs.setString(
      '$_prefix$key',
      jsonEncode({'value': value, 'expiresAt': expiresAt}),
    );
  }

  @override
  void delete(String key) => prefs.remove('$_prefix$key');

  @override
  void clear({String? prefix}) {
    final start = '$_prefix${prefix ?? ''}';
    for (final k in prefs.getKeys()) {
      if (k.startsWith(start)) prefs.remove(k);
    }
  }

  @override
  bool has(String key) => get<Object>(key) != null;
}
```
</details>

### 7. Type-Safe Functional Results with NanoResult

Handle operations with typed business errors without throwing exceptions, using modern Dart 3 `sealed class` pattern matching:

```dart
// 1. Return typed results from UseCases or Services:
Future<NanoResult<User, String>> login(String email, String password) async {
  if (password.length < 6) {
    return const NanoResult.failure('Password too short');
  }
  try {
    final user = await authApi.authenticate(email, password);
    return NanoResult.success(user);
  } catch (e) {
    return NanoResult.failure('Invalid credentials');
  }
}

// 2. Consume with Dart 3 Pattern Matching:
final result = await login('dev@nano.core', 'secret123');

final message = switch (result) {
  NanoSuccess(:final data) => 'Welcome back, ${data.name}!',
  NanoFailure(:final error) => 'Login failed: $error',
};

// 3. Or wrap any existing async call safely:
final safeResult = await NanoResult.runAsync(() => userRepository.getAll());
```

### 8. Reactive Forms, Internationalized Validators & NanoTextField

Build robust, strongly-typed forms with immutable entities, automatic view state updates via `updateForm`, and `BuildContext` i18n support:

#### 1. Define Form Entity & View State
```dart
class UserFormEntity extends NanoFormEntity {
  const UserFormEntity({
    this.name = '',
    this.document = '',
  });

  final String name;
  final String document;

  UserFormEntity copyWith({
    String Function()? name,
    String Function()? document,
  }) =>
      UserFormEntity(
        name: name != null ? name() : this.name,
        document: document != null ? document() : this.document,
      );

  @override
  List<Object?> get props => [name, document];
}

class RegisterViewState extends NanoFormState<UserFormEntity> {
  const RegisterViewState({super.form = const UserFormEntity()});

  RegisterViewState copyWith({UserFormEntity? form}) =>
      RegisterViewState(form: form ?? this.form);
}
```

#### 2. Manage via Controller with submit & reset
```dart
class RegisterController
    extends NanoFormController<RegisterViewState, UserFormEntity> {
  final UserRepository userRepository;

  RegisterController(this.userRepository)
      : super(initialState: const RegisterViewState());

  // 🎯 submit automatically validates all fields before execution:
  Future<void> saveUser() => submit(
    (form) => execute(
      // The server creates the id:
      () => userRepository.create(User(id: null, name: form.name)),
    ),
  );
}
```

Editing an existing record? Call `loadForm((s) => s.copyWith(form: loadedForm))` to set the values that `reset()` goes back to. `hasUnsavedChanges` then tells whether the user changed anything.

#### 3. Render with NanoForm & Reactive NanoTextField in View
```dart
NanoForm(
  controller: controller,
  child: Column(
    children: [
      NanoTextField(
        value: state.data?.form.name,
        label: 'Full Name',
        prefixIcon: const Icon(Icons.person_outline),
        validators: [
          NanoValidator.required('Name is required'),
          NanoValidator.minLength(3, 'Minimum 3 characters'),
        ],
        autoValidateMode: NanoAutoValidateMode.onUserInteraction,
        onChanged: (text) => controller.updateForm(
          (s) => s.copyWith(form: s.form.copyWith(name: () => text)),
        ),
      ),
      const SizedBox(height: 14),
      // Built-in Brazilian Document Validation (CPF, CNPJ, or Hybrid):
      NanoTextField(
        value: state.data?.form.document,
        label: 'Document (CPF or CNPJ)',
        prefixIcon: const Icon(Icons.badge_outlined),
        validators: [
          NanoValidator.required('Document is required'),
          NanoValidator.cpfOrCnpj('Please provide a valid CPF or CNPJ'),
        ],
        onChanged: (text) => controller.updateForm(
          (s) => s.copyWith(form: s.form.copyWith(document: () => text)),
        ),
      ),
      const SizedBox(height: 20),
      FilledButton(
        onPressed: controller.saveUser,
        child: const Text('Save User'),
      ),
    ],
  ),
)
```

#### 4. Built-in Native Validators (`NanoValidator`)
`nano_core` provides strongly typed, offline-first validators matching Flutter's standard `FormFieldValidator<T>`:

| Category | Validators |
|---|---|
| **Core Form** | `NanoValidator.required(msg)`, `NanoValidator.email(msg)`, `NanoValidator.minLength(len, msg)`, `NanoValidator.maxLength(len, msg)`, `NanoValidator.min(val, msg)`, `NanoValidator.max(val, msg)`, `NanoValidator.pattern(regex, msg)`, `NanoValidator.match(() => otherValue, msg)` |
| **Brazilian Documents** | `NanoValidator.cpf(msg)` (standard Modulo 11 check), `NanoValidator.cnpj(msg)` (supports both legacy numeric and new alphanumeric IN RFB 2.229/2024), `NanoValidator.cpfOrCnpj(msg)` (auto-detects by length) |
| **Cards & Payments** | `NanoValidator.creditCard(msg)` (Luhn algorithm), `NanoValidator.creditCardExpiration(msg)` (MM/YY or MM/YYYY future date), `NanoValidator.creditCardCvv(msg)` (3 or 4 digits) |


### 9. Structured Logging with NanoLogger & NanoLogFilter

Nano Core provides an enterprise-grade structured console logger with ANSI colors, method tracing, execution timestamps, and granular category filtering via `NanoLogFilter`.

#### 🛠️ Initialization & Granular Filtering

Configure logger presets, telemetry hooks, and filters centrally in your `main()` function:

```dart
void main() {
  // Central bootstrap configuration:
  NanoLogger.init(
    // Choose a preset or custom level list:
    filter: NanoEnvironment.isDevelopment
        ? const NanoLogFilter.all()
        : const NanoLogFilter.onlyErrors(),
    showTimestamp: true,
    showColors: true,
    maxStackTraceLines: 10,
    onError: (entry) {
      // Runs for errors and warnings, in release builds too. Leave it out if you register a NanoCrashObserver,
      // or each error recorded by NanoTelemetry is sent twice:
      FirebaseCrashlytics.instance.recordError(
        entry.error,
        entry.stackTrace,
        reason: entry.message,
      );
    },
  );

  runApp(const MyApp());
}
```

#### 🎯 NanoLogFilter Presets

| Filter Preset | Active Levels | Typical Use Case |
| :--- | :--- | :--- |
| `NanoLogFilter.all()` | `debug`, `info`, `success`, `warning`, `error`, `http` | Local Development |
| `NanoLogFilter.onlyErrors()` | `error` | Production / Release Builds |
| `NanoLogFilter.errorsAndWarnings()` | `warning`, `error` | Staging / QA Builds |
| `NanoLogFilter.onlyHttp()` | `http` | Network & API Traffic Debugging |
| `NanoLogFilter.none()` | *None (completely silent)* | Integration & Benchmark Tests |
| `NanoLogFilter.only([...])` | Custom selection | Custom debugging workflows |

#### 🪵 Logging Events

Log formatted, color-coded, and tagged events with method tracking and data inspection:

```dart
import 'package:nano_core/nano_core.dart';

// Info with method tracking and data payload:
NanoLogger.info(
  'User authenticated successfully',
  tag: 'AuthService',
  method: 'loginWithEmail',
  data: {'userId': '123', 'role': 'admin'},
);

// Success notification (using the short alias NanoLog or NLog):
NanoLog.success('Cache synchronized', tag: 'UserRepository');
NLog.info('Shortest syntax!');

// HTTP event with httpMethod and statusCode:
NLog.http(
  '/users',
  httpMethod: 'GET',
  statusCode: 200,
  tag: 'NanoHttp',
  method: 'getUsers',
  data: {'count': 2},
);

// Error reporting with exception, statusCode and stack trace:
NanoLog.error(
  'Failed to fetch user profile',
  statusCode: 404,
  tag: 'UserRepository',
  method: 'getById',
  data: {'id': '123'},
  error: exception,
  stackTrace: stackTrace,
);

// Dynamic runtime filter controls:
NanoLogger.setFilter(const NanoLogFilter.onlyHttp());
NanoLogger.disable(); // or NanoLogger.mute()
NanoLogger.enable();  // or NanoLogger.unmute()
```

> **Tip:** You can use `NanoLogger`, `NanoLog`, or `NLog` interchangeably as concise aliases.

### 10. Telemetry & Observability (NanoTelemetry, NanoAnalyticsObserver & NanoCrashObserver)

`nano_core` includes a **100% decoupled, zero-dependency Telemetry & Observability architecture**. The framework remains pure Dart/Flutter without coupling to any third-party SDK. 

Your application plugs into monitoring and analytics tools (Firebase Analytics, Firebase Crashlytics, Sentry, Datadog, Mixpanel) simply by implementing two pure observer contracts.

#### 🧩 1. The Pure Contracts

##### `NanoAnalyticsObserver`
```dart
abstract interface class NanoAnalyticsObserver {
  void onScreenView(String screenName, {Map<String, dynamic>? parameters});
  void onEvent(String name, {Map<String, dynamic>? parameters});
  void setUserId(String? id);
  void setUserProperty(String key, String value);
}
```

##### `NanoCrashObserver`
```dart
abstract interface class NanoCrashObserver {
  void recordError(
    dynamic error,
    StackTrace? stackTrace, {
    dynamic reason,
    bool fatal = false,
  });
  void log(String message); // Diagnostic Breadcrumbs
  void setCustomKey(String key, Object value);
  void setUserId(String? id);
}
```

---

#### 🚀 2. Implementing Observers (Example: Firebase)

In your client application, implement the contracts using your chosen SDKs:

```dart
// 1. Analytics Observer (Firebase Analytics):
class MyFirebaseAnalyticsObserver implements NanoAnalyticsObserver {
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  // Firebase accepts only text and numbers:
  Map<String, Object>? _toFirebase(Map<String, dynamic>? parameters) =>
      parameters == null
      ? null
      : {
          for (final MapEntry(:key, :value) in parameters.entries)
            if (value != null) key: value is num ? value : '$value',
        };

  @override
  void onScreenView(String screenName, {Map<String, dynamic>? parameters}) {
    _analytics.logScreenView(
      screenName: screenName,
      parameters: _toFirebase(parameters),
    );
  }

  @override
  void onEvent(String name, {Map<String, dynamic>? parameters}) {
    _analytics.logEvent(name: name, parameters: _toFirebase(parameters));
  }

  @override
  void setUserId(String? id) => _analytics.setUserId(id: id);

  @override
  void setUserProperty(String key, String value) {
    _analytics.setUserProperty(name: key, value: value);
  }
}

// 2. Crash Observer (Firebase Crashlytics):
class MyFirebaseCrashObserver implements NanoCrashObserver {
  final FirebaseCrashlytics _crashlytics = FirebaseCrashlytics.instance;

  @override
  void recordError(
    dynamic error,
    StackTrace? stackTrace, {
    dynamic reason,
    bool fatal = false,
  }) {
    _crashlytics.recordError(
      error,
      stackTrace,
      reason: reason,
      fatal: fatal,
    );
  }

  @override
  void log(String message) => _crashlytics.log(message);

  @override
  void setCustomKey(String key, Object value) {
    _crashlytics.setCustomKey(key, value);
  }

  @override
  void setUserId(String? id) => _crashlytics.setUserIdentifier(id ?? '');
}
```

---

#### 💉 3. Centralized Injections (`NanoDefaultInjections`)

Register your observers once during app bootstrap. `NanoDefaultInjections` registers `NanoTelemetry` into `GetIt`:

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  NanoDefaultInjections.init(
    GetIt.I,
    analyticsObservers: [
      MyFirebaseAnalyticsObserver(),
      // You can pass multiple tools simultaneously (e.g. Mixpanel, Datadog)!
    ],
    crashObservers: [
      MyFirebaseCrashObserver(),
      // e.g. SentryCrashObserver()
    ],
  );

  runApp(const MyApp());
}
```

---

#### ⚡ 4. Automatic Screen Tracking & Crash Wiring

When telemetry observers are configured, the framework handles the heavy lifting automatically:

1. **Anti-Cardinality Screen Tracking**: `NanoRouter` and `NanoRouteObserver` automatically track `PageRoute` screen views. Canonical route templates (e.g., `"/product/:id"`) are sent as `screenName`; path values, query string and fragment are never sent. The observer injected by `NanoApp` does not send route arguments either; in your own `NanoRouteObserver`, pass `trackArguments: false` when they may hold personal data.
2. **Automatic Flutter & Platform Crash Wiring**: When a `NanoCrashObserver` is registered, `NanoApp` connects `FlutterError.onError` (`fatal: false`) and `PlatformDispatcher.instance.onError` (`fatal: true`) to `NanoTelemetry.recordError`.
3. **Smart Repository Telemetry**: `NanoRepository` reports JSON parsing/adapter exceptions (e.g. `TypeError`, `FormatException`) as bugs via `recordError`, while failed requests (offline, 401, timeouts) are recorded as diagnostic breadcrumbs (`NanoTelemetry.log`). Both carry the base endpoint, never the id or the server text.

```dart
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return NanoApp(
      router: myNanoRouter,
      // NanoApp automatically wires global crashes and injects NanoRouteObserver!
    );
  }
}
```

---

#### 🎯 5. Manual Event Tracking & Error Logging

##### In Controllers / Services:
```dart
// Custom business event:
NanoTelemetry.onEvent('checkout_completed', parameters: {
  'order_id': 'ORD-9821',
  'total': 250.0,
});

// Identify user on login / logout:
NanoTelemetry.setUserId('user_42');
NanoTelemetry.setUserId(null); // On logout
```

##### In Try / Catch:
```dart
try {
  await paymentService.charge();
} catch (e, s) {
  // 1-line catch ergonomics:
  // 1. Dispatches to all registered NanoCrashObservers
  // 2. Formats and prints locally via NanoLogger.error (default debugPrint: true)
  NanoTelemetry.recordError(
    e,
    s,
    reason: 'Payment transaction failed',
  );
}
```

### 11. Universal State Management (BLoC, Cubit, MobX, GetX, Signals)

`NanoScaffold` can observe any external state management library via the lightweight `NanoStateObservable` contract or using out-of-the-box generic adapters:

#### ⚡ Option A: Out-of-the-Box Generic Adapters (Zero Boilerplate)

```dart
// 1. Any Stream (BLoC, Cubit, RxDart, WebSockets):
final blocController = NanoStreamAdapter<UserState, BlocState>(
  stream: userBloc.stream,
  initialState: InitialState(),
  mapper: (blocState) => switch (blocState) {
    UserLoading() => LoadingState(),
    UserSuccess(:final user) => SuccessState(data: user),
    _ => InitialState(),
  },
);

// 2. Any Listenable (ValueNotifier, ChangeNotifier, Provider, Flutter signals).
// A MobX store is not a Listenable: use the class adapter below.
final storeController = NanoListenableAdapter<UserState>(
  listenable: userStore,
  stateGetter: () => userStore.isBusy
      ? LoadingState()
      : SuccessState(data: userStore.user),
);

// Use directly in NanoScaffold with reactive listener, toasts & fallback messages:
NanoScaffold(
  controller: blocController,
  defaultErrorMessage: 'An unexpected error occurred', // Fallback for ErrorState(key: null)
  defaultWarningMessage: 'Please review your input',   // Fallback for WarningState(key: null)
  listener: (context, state) {
    if (state is SuccessState) {
      // Execute one-time side-effects (navigation, dialogs, analytics)
    }
  },
  builder: (context, state) => Text('User: ${state.data?.name}'),
);
```

> [!NOTE]
> **Notification & Feedback Priority Order (`ErrorState` / `WarningState`):**
> 1. **Custom Hook**: If `onCustomError` or `onCustomWarning` is provided, it is invoked and bypasses automatic toasts.
> 2. **Typed Key Message**: If `key?.message(context)` produces a non-empty string, it is displayed via `NanoToast`.
> 3. **Fallback Default**: If `key` is `null` or produces an empty string, `defaultErrorMessage` or `defaultWarningMessage` is displayed if non-empty.
> 4. **Silent (No-op)**: If no message is found, no empty toast is displayed, ensuring zero visual bugs.

#### 🛠️ Option B: Custom Class Implementation

<details>
<summary><b>1. BLoC / Cubit Class Adapter</b></summary>

```dart
class UserCubitAdapter extends ChangeNotifier
    implements NanoStateObservable<UserState> {
  final UserCubit cubit;
  late final StreamSubscription _sub;

  UserCubitAdapter(this.cubit) {
    _sub = cubit.stream.listen((_) => notifyListeners());
  }

  @override
  ValueListenable<NanoNavigationEvent?>? get navigation => null;

  @override
  NanoState<UserState> get state => switch (cubit.state) {
    UserLoading() => LoadingState(),
    UserSuccess(:final user) => SuccessState(data: user),
    UserError() => ErrorState(null),
    _ => InitialState(),
  };

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
```
</details>

<details>
<summary><b>2. MobX Class Adapter</b></summary>

```dart
class UserMobxAdapter extends ChangeNotifier
    implements NanoStateObservable<UserState> {
  final UserStore store;
  late final ReactionDisposer _disposer;

  UserMobxAdapter(this.store) {
    // Read here every observable that `state` uses:
    _disposer = reaction(
      (_) => (store.isLoading, store.user),
      (_) => notifyListeners(),
    );
  }

  @override
  ValueListenable<NanoNavigationEvent?>? get navigation => null;

  @override
  NanoState<UserState> get state {
    if (store.isLoading) return LoadingState();
    if (store.user != null) return SuccessState(data: store.user!);
    return InitialState();
  }

  @override
  void dispose() {
    _disposer();
    super.dispose();
  }
}
```
</details>

<details>
<summary><b>3. GetX Class Adapter</b></summary>

```dart
class UserGetxAdapter extends ChangeNotifier
    implements NanoStateObservable<UserState> {
  final UserController getxController;
  late final Worker _worker;

  UserGetxAdapter(this.getxController) {
    _worker = ever(getxController.stateRx, (_) => notifyListeners());
  }

  @override
  ValueListenable<NanoNavigationEvent?>? get navigation => null;

  @override
  NanoState<UserState> get state => getxController.stateRx.value;

  @override
  void dispose() {
    _worker.dispose();
    super.dispose();
  }
}
```
</details>

<details>
<summary><b>4. Signals / ValueNotifier Class Adapter</b></summary>

```dart
class UserSignalsAdapter extends ChangeNotifier
    implements NanoStateObservable<UserState> {
  final Signal<NanoState<UserState>> signalState;
  late final VoidCallback _cleanup;

  UserSignalsAdapter(this.signalState) {
    _cleanup = effect(() {
      signalState.value; // register dependency
      notifyListeners();
    });
  }

  @override
  ValueListenable<NanoNavigationEvent?>? get navigation => null;

  @override
  NanoState<UserState> get state => signalState.value;

  @override
  void dispose() {
    _cleanup();
    super.dispose();
  }
}
```
</details>

---

### 12. Debounced Search Inputs

Delay expensive operations or search API calls until the user pauses typing:

```dart
// Native integration with NanoTextField:
NanoTextField(
  label: 'Search products...',
  prefixIcon: const Icon(Icons.search),
  debounceDuration: const Duration(milliseconds: 400),
  onChanged: (query) => controller.search(query),
)

// Or using standalone NanoDebouncer:
final debouncer = NanoDebouncer(duration: const Duration(milliseconds: 300));
debouncer.run(() => fetchSearchResults(query));
```

---

### 13. Reactive Connectivity & Offline Handling

`NanoConnectivity` holds the current status and notifies the UI. It starts as `wifi` and does not check the network by itself: feed it with `updateStatus` from the source you choose, such as [`connectivity_plus`](https://pub.dev/packages/connectivity_plus):

```dart
// 1. Register in NanoDefaultInjections:
final connectivity = NanoConnectivity();
NanoDefaultInjections.register(connectivity: connectivity);

// 2. Feed it (example with connectivity_plus):
Connectivity().onConnectivityChanged.listen(
  (results) => connectivity.updateStatus(
    results.contains(ConnectivityResult.none)
        ? NanoConnectivityStatus.none
        : NanoConnectivityStatus.wifi,
  ),
);

// 3. Observe in NanoScaffold with custom connectivityBuilder:
NanoScaffold<ProductsState, ProductsMessages>(
  controller: controller,
  connectivityBuilder: (context, status) => switch (status) {
    NanoConnectivityStatus.none => Container(
      color: Colors.red.withValues(alpha: 0.9),
      padding: const EdgeInsets.all(8),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.wifi_off, color: Colors.white, size: 18),
          SizedBox(width: 8),
          Text(
            'No internet connection',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    ),
    _ => null,
  },
  builder: (context, state) => ...,
)
```

---

### 14. Encapsulated Commands (NanoCommand & NanoCommandBuilder)

Encapsulate individual user actions and async operations into reactive commands with granular button loading indicators:

```dart
// 1. Define commands inside your controller using nanoCommand0 / nanoCommand1:
class LoginController extends NanoController<LoginViewState> {
  LoginController(this.repository)
      : super(initialState: const LoginViewState());

  final AuthRepository repository;

  // Parameterless command with auto-dispose:
  late final refreshCommand = nanoCommand0<void>(
    repository.fetchProfile,
  );

  // Single-argument command with declarative success callback & auto-dispose:
  late final signInCommand = nanoCommand1<String, bool>(
    repository.signIn,
    onSuccess: (success) {
      emitSuccess(data: viewState.copyWith(isAuthenticated: success));
    },
    onError: (error) {
      // Custom error handling (the command is already in ErrorState)
    },
  );

  @override
  Future<void> init(String? id) async {}

  void handleSignIn(String provider) => signInCommand.run(provider);
}

// 2. Reactively bind individual buttons in UI:
NanoCommandBuilder<bool>(
  command: controller.signInCommand,
  builder: (context, cmdState) => ElevatedButton(
    onPressed: cmdState is LoadingState
        ? null
        : () => controller.signInCommand.run('google'),
    child: cmdState is LoadingState
        ? const CircularProgressIndicator()
        : const Text('Sign in with Google'),
  ),
)
```

- **Running again before the answer**: the command shows only the last run, so an old search or refresh that answers late never replaces the new one.
- **Callbacks**: `onSuccess` and `onError` run for every run, so canceling two items in a row gives both answers. Show the results of a search from the command, not from a copy kept in `onSuccess`.
- **Command or `execute`**: use a command for what can run again, such as a search or a refresh. `execute` shows every answer, even one that arrives late.

---

### 15. Model Adapters (NanoReadAdapter, NanoWriteAdapter & NanoAdapter)

Segregated serialization and deserialization contracts following the Interface Segregation Principle, complete with built-in safe list handling (`fromList` and `toList`):

```dart
// 1. Read-Only Adapter (API responses):
class ProductAdapter extends NanoReadAdapter<Product> {
  const ProductAdapter();

  @override
  Product fromMap(Map<String, dynamic> map) => Product(
    id: map['id'] as String,
    name: map['name'] as String,
  );
}

// Safely parse nested lists and enum lists from API JSON with zero manual casting:
final products = const ProductAdapter().fromList(json['products']);
final roles = const ProductAdapter().enumList<Role>(json['roles'], Role.values);

// 2. Write-Only / Query Adapter (POST/PUT request payloads & URL query parameters):
class CreateOrderAdapter extends NanoWriteAdapter<OrderDraft> {
  const CreateOrderAdapter();

  static const _itemAdapter = OrderItemAdapter();

  @override
  Map<String, dynamic> toMap(OrderDraft draft) => {
    'customerId': draft.customerId,
    // Safely serialize nested list of entities to List<Map<String, dynamic>>:
    'items': _itemAdapter.toList(draft.items),
  };
}

// 3. Bidirectional Adapter (Full CRUD entities):
class UserAdapter extends NanoAdapter<User> {
  const UserAdapter();

  @override
  User fromMap(Map<String, dynamic> map) => User(
    id: map['id'] as String,
    name: map['name'] as String,
  );

  @override
  Map<String, dynamic> toMap(User user) => {
    'id': user.id,
    'name': user.name,
  };
}
```

---

### 16. Dependency Injection (NanoInjections, Async Binds & NanoDefaultInjections)

Manage scoped dependency lifecycles with `GetIt` supporting both synchronous and asynchronous bindings without manual scope management:

```dart
// 1. Root Application Injections (Supports async bindings with `Future<void> binds`):
class AppInjections extends NanoInjections {
  const AppInjections({super.scope = 'app_global'});

  @override
  Future<void> binds(GetIt i) async {
    final prefs = await SharedPreferences.getInstance();
    final cache = await AppHiveCache.init();
    final storage = AppSharedPreferencesStorage(prefs);

    final config = AppEnvironments.current;
    i.registerSingleton<AppConfig>(config);

    // Tokens are credentials: your own NanoStorage encrypted at rest.
    final authRepository = AuthRepository(
      storage: await AuthTokenStorage.open(),
    );
    i.registerSingleton<AuthRepository>(authRepository);

    final client = AppDioHttpClient(
      baseUrl: config.apiBaseUrl,
      interceptors: [
        NanoAuthInterceptor(
          authRepository: authRepository,
          refreshOnUnauthorized: true,
          excludePaths: const ['/auth/login', '/auth/token'],
          allowedHosts: [Uri.parse(config.apiBaseUrl).host],
        ),
        if (config.logEnabled) const NanoHttpLogInterceptor(),
      ],
    );

    // Initialize default framework services:
    NanoDefaultInjections.init(
      i,
      client: client,
      storage: storage,
      cache: cache,
    );
  }
}

// 2. Minimalist Main Bootstrap:
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await const AppInjections()();
  runApp(const App());
}

// 3. Feature/Module Injections (Synchronous bindings):
class LoginInjections extends NanoInjections {
  const LoginInjections({super.scope = 'login'});

  @override
  void binds(GetIt i) {
    // AuthRepository lives in AppInjections: this scope is dropped with the login page.
    i.registerFactory<LoginController>(
      () => LoginController(i<AuthRepository>()),
    );
  }
}
```

---

### 17. Native Skeleton Loading & Wave Shimmer (NanoSkeleton & NanoShimmer)

`nano_core` provides a 100% native, zero-dependency skeleton loading design system and GPU-accelerated wave gradient shimmer animation widget powered by Flutter's built-in `ShaderMask` and `AnimatedBuilder`.

#### 1. Ready-to-Use Layout Presets
Quickly render complete layout placeholders without building ad-hoc loading widgets:

```dart
// 1. Shimmering List of avatar and text lines:
NanoShimmer(
  child: NanoSkeleton.list(items: 5, spacing: 16),
)

// 2. Structural Card skeleton:
NanoShimmer(
  child: NanoSkeleton.card(height: 140),
)

// 3. Responsive Grid of skeleton tiles:
NanoShimmer(
  child: NanoSkeleton.grid(
    columns: 2,
    rows: 3,
    itemHeight: 100,
    spacing: 12,
  ),
)
```

#### 2. Geometric Building Blocks (Primitives)
Assemble custom loading skeletons using elementary shapes:

```dart
NanoShimmer(
  child: Row(
    children: [
      NanoSkeleton.circle(size: 56),
      const SizedBox(width: 16),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NanoSkeleton.text(lines: 2, lineSpacing: 6),
            const SizedBox(height: 8),
            NanoSkeleton.box(width: 120, height: 14),
          ],
        ),
      ),
    ],
  ),
)
```

#### 3. GPU-Accelerated Ghost Masking (`NanoSkeleton.mask`)
Wrap any existing widget tree with `.mask()`. When `loading: true`, it automatically converts all visual child shapes into shimmering silhouettes while preserving the exact layout geometry:

```dart
NanoSkeleton.mask(
  loading: state is LoadingState,
  child: UserProfileCard(user: state.data?.user),
)
```

#### 4. Directional Wave Shimmer (`NanoShimmerDirection`)
Customize wave motion direction (`ltr`, `rtl`, `ttb`, `btt`), duration, base and highlight colors:

```dart
NanoShimmer(
  direction: NanoShimmerDirection.rtl, // Right-to-Left wave
  duration: const Duration(milliseconds: 1200),
  baseColor: Colors.grey.shade800,
  highlightColor: Colors.grey.shade600,
  child: NanoSkeleton.card(),
)
```

#### 5. Native Integration with `NanoPaginatedListView` & `NanoScaffold`
`NanoPaginatedListView` natively defaults to `NanoSkeleton.list()` as its initial loading placeholder:

```dart
// NanoPaginatedListView displays shimmering skeleton rows while paginator.loadFirstPage() runs:
NanoPaginatedListView<User>(
  paginator: controller.paginator,
  itemBuilder: (context, user, index) => UserTile(user: user),
  // Optional custom loading override:
  loadingWidget: const NanoLoadingOverlay(),
)

// NanoScaffold page loading slot:
NanoScaffold<UserState, UserMessages>(
  controller: controller,
  loadingWidget: Padding(
    padding: const EdgeInsets.all(16),
    child: NanoSkeleton.list(items: 6),
  ),
  builder: (context, state) => ...,
)
```

---

### 18. Responsive Layout & Context Namespaces (NanoResponsiveLayout, context.screen & context.theme)

`nano_core` provides a lightweight, modular, and ergonomic toolkit for responsive design and context-driven helpers, fully optimized with `MediaQuery.sizeOf(context)` to prevent unnecessary widget rebuilds.

#### 1. Context Screen Namespace (`context.screen`)
Access screen metrics, breakpoints, and device types cleanly through the `context.screen` domain:

```dart
// Breakpoint checks:
if (context.screen.isMobile) { ... }
if (context.screen.isTablet) { ... }
if (context.screen.isDesktop) { ... }

// Dimension queries (optimized with MediaQuery.sizeOf):
final width = context.screen.width;
final height = context.screen.height;
final size = context.screen.size;
final deviceType = context.screen.deviceType; // NanoDeviceType enum

// One-line adaptive value with automatic desktop fallback for tablets:
final padding = context.screen.responsive<double>(
  mobile: 16.0,
  desktop: 32.0,
  tablet: 24.0, // Optional: defaults to desktop if omitted
);
```

#### 2. Context Theme Namespace (`context.theme`)
Direct, clean access to visual styles, color schemes, and brightness checks without verbose boilerplate:

```dart
// Instant dark/light mode checks:
if (context.theme.isDark) { ... }
if (context.theme.isLight) { ... }

// High-frequency style shortcuts:
final primaryColor = context.theme.colors.primary;
final titleStyle = context.theme.text.titleLarge;
final themeData = context.theme.data;
```

#### 3. Adaptive Tree Branching (`NanoResponsiveLayout`)
Render distinct component trees for different device form factors with automatic tablet-to-desktop fallback:

```dart
NanoResponsiveLayout(
  mobile: (context) => const MobileUserFeed(),
  desktop: (context) => const DesktopUserFeed(),
  tablet: (context) => const TabletUserFeed(), // Optional: defaults to desktop
)
```

#### 4. Responsive Flex Axis Switching (`NanoResponsiveLayout.flex`)
Dynamically switch a shared list of children between a horizontal `Row` (desktop/tablet) and a vertical `Column` (mobile), configured via `NanoResponsiveFlexConfig` with cascading viewport overrides:

```dart
NanoResponsiveLayout.flex(
  // Base configuration applied across all viewports:
  config: const NanoResponsiveFlexConfig(
    spacing: 16.0,
    crossAxisAlignment: CrossAxisAlignment.center,
  ),
  // Viewport-specific overrides (merges seamlessly with base config):
  mobileConfig: const NanoResponsiveFlexConfig(
    spacing: 8.0,
    crossAxisAlignment: CrossAxisAlignment.stretch, // Actions stretch on mobile
    reverse: true, // Reverses children in column layout (e.g. actions above content)
  ),
  children: [
    const UserSummaryWidget(),
    const ActionButtonsGroup(),
  ],
)
```

---

### 19. Cross-Platform Biometric Authentication (`NanoBiometrics` & `NanoBiometricProtectedRoute`)

`nano_core` provides a 100% zero-dependency architectural contract for biometric authentication along with a declarative router guard that seamlessly intercepts unauthorized route visits.

#### 1. The Zero-Dependency Contract (`NanoBiometrics`)
Pure abstract contract with zero native bloat in core:

```dart
abstract class NanoBiometrics {
  Future<bool> isAvailable();
  Future<List<NanoBiometricType>> getAvailableTypes();
  Future<bool> authenticate([NanoBiometricOptions? options]);
}
```

Value object `NanoBiometricOptions` has zero hardcoded strings for complete i18n/l10n flexibility:

```dart
final options = NanoBiometricOptions(
  reason: 'Authenticate to access your secure wallet',
  cancelTitle: 'Use PIN instead',
);
```

#### 2. Declarative Biometric Route Guard (`NanoBiometricProtectedRoute`)
Protect sensitive routes declaratively with automatic biometric gating, hardware availability checks, and fallback redirection. Register your `NanoBiometrics` implementation in `GetIt` (or pass it in `biometrics:`): without one, every visit goes to `redirectTo`, which must be a registered route.

```dart
NanoRouter(
  routes: [
    NanoBiometricProtectedRoute(
      redirectTo: '/pin-fallback',
      optionsBuilder: (context) => NanoBiometricOptions(
        reason: context.l10n.biometricPrompt,
      ),
      routes: [
        NanoRoute(
          path: '/wallet',
          builder: (context, args) => const WalletPage(),
        ),
      ],
    ),
  ],
)
```

---

### 20. Universal Date & Timestamp Utilities (`NanoDateTimeExtension`)

Zero-dependency extension on `DateTime` for standard Unix timestamp conversions and daily calendar boundaries:

```dart
final now = DateTime.now();

// Unix timestamps:
final int seconds = now.timestampSeconds; // Seconds since epoch (REST API & database standard)
final int millis = now.timestampMillis;   // Milliseconds since epoch

// Calendar day boundaries:
final DateTime start = now.startOfDay; // 2026-10-01 00:00:00.000
final DateTime end = now.endOfDay;     // 2026-10-01 23:59:59.999999

// Calendar predicates:
if (now.isToday) print('Today');
if (now.isYesterday) print('Yesterday');
if (now.isSameDay(anotherDate)) print('Same day');
if (now.isBetween(startDate, endDate)) print('Within range');
```

---

### 21. Safe Collections & String Parsing (`NanoIterableExtension` & `NanoStringExtension`)

Zero-dependency utilities for safe iterable querying and resilient timestamp parsing:

```dart
// Safe Iterable querying (returns null instead of throwing StateError):
final item = items.firstWhereOrNull((element) => element.id == targetId);

// Safe Enum lookup by name (supports optional case-insensitive fallback):
final role = Role.values.byNameOrNull(rawRole, caseSensitive: false);

// Resilient ISO-8601 parsing (handles null, empty, or malformed strings):
final DateTime? createdAt = rawDateString.toDateTimeOrNull();
```

### 22. Reactive Navigation (`NanoNavigationEvent` & `NanoNavigationMode`)

Decouple navigation side-effects from widgets and asynchronous callbacks. Controllers emit one-shot navigation events that are cleanly executed or intercepted by `NanoScaffold`:

```dart
// 1. Controller emits one-shot navigation (cleared in microtask):
class LoginController extends NanoController<LoginState> {
  LoginController() : super(initialState: const LoginState());

  @override
  Future<void> init(String? id) async {}

  void onLoginSuccess() {
    emitNavigation(AppRoutes.home, mode: NanoNavigationMode.replace);
  }
}

// 2. NanoScaffold resolves navigation automatically:
NanoScaffold<LoginState, NanoMessageKey>(
  controller: controller,
  autoNavigate: true, // Defaults to true
  onNavigate: (context, event) {
    // Optional interceptor: return true to cancel automatic navigation
    if (event.routeName == '/restricted') {
      showCustomDialog(context);
      return true; // Cancel default transition
    }
    return false; // Proceed with Navigator transition
  },
  builder: (context, state) => LoginForm(),
)
```

#### Refreshing a Page When the User Comes Back

A page stays open below the one it opens and keeps its old data. Pass `onReturnToPage` to refresh it when the user comes back, no matter who opened the other page: a tap, the controller or a deep link.

```dart
NanoScaffold<OrdersState, OrdersMessages>(
  controller: controller,
  onReturnToPage: controller.refresh,
  builder: (context, state) => OrderList(orders: state.data?.orders ?? const []),
)
```

Each callback of `NanoScaffold` has its own moment:

| Callback | Runs when |
|---|---|
| `listener` | the state of the controller changes |
| `onNavigate` | the controller asks to open another page |
| `onReturnToPage` | the user comes back to this page |

- **Not called by**: dialogs, bottom sheets and returning to the app from the background.
- **One way only**: do not also wait for the navigation to end (`await context.toNamed(...)`), or the page refreshes twice.
- **Tabs**: when a page opened above the shell closes, every tab that passes `onReturnToPage` is called.

---

## 💖 Supporting & Sponsoring

`nano_core` is an open-source framework created to elevate architecture, performance, and developer experience in Flutter multiplatform applications. If this framework saved you time or is helping your team, consider supporting its continuous development:

- ⭐ **Star the Project**: Give us a star on [GitHub](https://github.com/durvalperipato/nano-core) to help more developers discover the project!
- ☕ **Buy Me a Coffee**: Support development via [Buy Me a Coffee](https://buymeacoffee.com/nanodevs)
- 🔑 **PIX (Brazil)**: `durvalperipatoneto@gmail.com`

---

## 💬 Community, Support & Feedback

- 🐛 **Issue Tracker**: [GitHub Issues](https://github.com/durvalperipato/nano-core/issues)
- ✉️ **Direct Contact**: [durvalana8893@gmail.com](mailto:durvalana8893@gmail.com)
- 🌐 **Website**: [nanodevs.com.br](https://nanodevs.com.br)
- 💼 **Author**: [Durval Peripato Neto](https://github.com/durvalperipato)

---

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
