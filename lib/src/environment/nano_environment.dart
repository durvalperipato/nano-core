import 'nano_environment_type.dart';

/// Utility for querying runtime environment flags, build modes, and
/// compile-time environment variables with automatic production/development
/// detection.
abstract final class NanoEnvironment {
  /// Whether the application is running in production release mode (compiled
  /// with `dart.vm.product`).
  static const bool isProduction = bool.fromEnvironment('dart.vm.product');

  /// Whether the application is running in profile mode (compiled with
  /// `dart.vm.profile`).
  static const bool isProfile = bool.fromEnvironment('dart.vm.profile');

  /// Whether the application is running in debug/development mode.
  static const bool isDevelopment = !isProduction && !isProfile;

  /// Current [NanoEnvironmentType] based on the Flutter compilation mode.
  static NanoEnvironmentType get currentType {
    if (isProduction) return NanoEnvironmentType.production;
    if (isProfile) return NanoEnvironmentType.profile;
    return NanoEnvironmentType.development;
  }

  /// Custom environment name passed via `--dart-define ENV=<name>`.
  ///
  /// Defaults to `production` when compiled in release mode, and `development`
  /// otherwise.
  static const String currentEnvName = String.fromEnvironment(
    'ENV',
    defaultValue: isProduction ? 'production' : 'development',
  );

  /// Never sees `--dart-define` values in compiled apps: Dart only provides
  /// them to `const` expressions. Native apps get [defaultValue] and web apps
  /// throw an [UnsupportedError].
  // TODO(cleanup): Remove in version 2.0.0
  @Deprecated(
    'Use const String.fromEnvironment(...) instead. '
    'Will be removed in 2.0.0.',
  )
  static String getString(String key, {String defaultValue = ''}) =>
      String.fromEnvironment(key, defaultValue: defaultValue);

  /// Never sees `--dart-define` values in compiled apps: Dart only provides
  /// them to `const` expressions. Native apps get [defaultValue] and web apps
  /// throw an [UnsupportedError].
  // TODO(cleanup): Remove in version 2.0.0
  @Deprecated(
    'Use const bool.fromEnvironment(...) instead. '
    'Will be removed in 2.0.0.',
  )
  static bool getBool(String key, {bool defaultValue = false}) =>
      bool.fromEnvironment(key, defaultValue: defaultValue);

  /// Never sees `--dart-define` values in compiled apps: Dart only provides
  /// them to `const` expressions. Native apps get [defaultValue] and web apps
  /// throw an [UnsupportedError].
  // TODO(cleanup): Remove in version 2.0.0
  @Deprecated(
    'Use const int.fromEnvironment(...) instead. '
    'Will be removed in 2.0.0.',
  )
  static int getInt(String key, {int defaultValue = 0}) =>
      int.fromEnvironment(key, defaultValue: defaultValue);

  /// Never sees `--dart-define` values in compiled apps: Dart only provides
  /// them to `const` expressions. Native apps get [defaultValue] and web apps
  /// throw an [UnsupportedError].
  // TODO(cleanup): Remove in version 2.0.0
  @Deprecated(
    'Use double.tryParse(const String.fromEnvironment(...)) instead. '
    'Will be removed in 2.0.0.',
  )
  static double getDouble(String key, {double defaultValue = 0.0}) {
    final value = String.fromEnvironment(key);
    return double.tryParse(value) ?? defaultValue;
  }
}

/// A concise alias for [NanoEnvironment].
typedef NanoEnv = NanoEnvironment;
