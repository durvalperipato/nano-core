import 'package:nano_core/nano_core.dart';

/// Keeps the token in memory, so every restart begins signed out.
///
/// A real app must use a storage encrypted at rest: tokens are credentials.
class MockTokenStorage extends NanoStorage {
  final Map<String, Object?> _values = {};

  @override
  T? get<T>(String key) => _values[key] as T?;

  @override
  void set<T>(String key, T value) => _values[key] = value;

  @override
  void delete(String key) => _values.remove(key);

  @override
  void clear({String? prefix}) =>
      _values.removeWhere((key, _) => key.startsWith(prefix ?? ''));

  @override
  bool has(String key) => _values.containsKey(key);
}
