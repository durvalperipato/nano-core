/// Holds arguments passed to a route during navigation.
///
/// Supports in-memory [data], dynamic route [pathParameters], and URL
/// [queryParameters].
class NanoRouteArgs {
  /// Creates a new [NanoRouteArgs] instance.
  const NanoRouteArgs({
    this.data,
    this.pathParameters = const <String, String>{},
    this.queryParameters = const <String, String>{},
  });

  /// The raw arguments object provided to the route in memory.
  final Object? data;

  /// Dynamic path parameters extracted from URL patterns (e.g. `{'id': '42'}`).
  final Map<String, String> pathParameters;

  /// Query parameters extracted from the route URL (e.g. `{'tab': 'reviews'}`).
  final Map<String, String> queryParameters;

  /// Retrieves a path parameter by [key].
  String? pathParam(String key) => pathParameters[key];

  /// Retrieves a path parameter as an [int], or `null` when it is not a number.
  int? pathParamInt(String key) => int.tryParse(pathParameters[key] ?? '');

  /// Retrieves a query parameter by [key].
  String? queryParam(String key) => queryParameters[key];

  /// Retrieves a query parameter as an [int] or returns [defaultValue].
  int? queryParamInt(String key, {int? defaultValue}) {
    final value = queryParameters[key];
    if (value == null) return defaultValue;
    return int.tryParse(value) ?? defaultValue;
  }

  /// Retrieves a query parameter as a [bool] or returns [defaultValue].
  ///
  /// Considers `'true'`, `'1'`, `'yes'` (case-insensitive) as `true`.
  bool? queryParamBool(String key, {bool? defaultValue}) {
    final value = queryParameters[key]?.toLowerCase();
    if (value == null) return defaultValue;
    if (value == 'true' || value == '1' || value == 'yes') return true;
    if (value == 'false' || value == '0' || value == 'no') return false;
    return defaultValue;
  }

  /// Retrieves a query parameter as a [double] or returns [defaultValue].
  double? queryParamDouble(String key, {double? defaultValue}) {
    final value = queryParameters[key];
    if (value == null) return defaultValue;
    return double.tryParse(value) ?? defaultValue;
  }

  /// Casts [data] directly to the expected type [T].
  ///
  /// [data] only comes from inside the app, never from the address. Read here
  /// what a link must not fill in, such as the amount and payee of a transfer.
  T? as<T>() {
    final raw = data;
    if (raw is T) return raw;
    return null;
  }
}
