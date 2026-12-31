/// Base class providing value-based equality comparison for objects.
///
/// Lists, sets and maps in [props] are compared by their content.
class NanoEquatable {
  /// Const constructor.
  const NanoEquatable();

  /// List of properties used to evaluate value equality.
  List<Object?> get props => [];

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! NanoEquatable) return false;
    if (runtimeType != other.runtimeType) return false;

    if (props.length != other.props.length) return false;
    for (int i = 0; i < props.length; i++) {
      if (!_equals(props[i], other.props[i])) return false;
    }
    return true;
  }

  @override
  int get hashCode => _hash(props);

  static bool _equals(Object? a, Object? b) {
    if (identical(a, b)) return true;
    if (a is List && b is List) {
      if (a.length != b.length) return false;
      for (var i = 0; i < a.length; i++) {
        if (!_equals(a[i], b[i])) return false;
      }
      return true;
    }
    if (a is Set && b is Set) return a.length == b.length && b.containsAll(a);
    if (a is Map && b is Map) {
      return a.length == b.length &&
          a.keys.every((key) => b.containsKey(key) && _equals(a[key], b[key]));
    }
    return a == b;
  }

  static int _hash(Object? value) => switch (value) {
    final List<Object?> list => Object.hashAll(list.map(_hash)),
    final Set<Object?> set => Object.hashAllUnordered(set),
    final Map<Object?, Object?> map => Object.hashAllUnordered(
      map.entries.map((entry) => Object.hash(entry.key, _hash(entry.value))),
    ),
    _ => value.hashCode,
  };
}
