import 'package:flutter_test/flutter_test.dart';
import 'package:nano_core/nano_core.dart';

class _SampleEquatable extends NanoEquatable {
  const _SampleEquatable(this.id, this.name, [this.tags = const []]);

  final int id;
  final String name;
  final List<String> tags;

  @override
  List<Object?> get props => [id, name, tags];
}

class _AnotherEquatable extends NanoEquatable {
  const _AnotherEquatable(this.id, this.name);

  final int id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}

void main() {
  group('NanoEquatable', () {
    test('returns true for identical instances', () {
      const item = _SampleEquatable(1, 'Item');
      expect(item == item, isTrue);
    });

    test('returns true for instances with identical props', () {
      const item1 = _SampleEquatable(1, 'Item', ['tag1']);
      const item2 = _SampleEquatable(1, 'Item', ['tag1']);

      expect(item1 == item2, isTrue);
      expect(item1.hashCode, equals(item2.hashCode));
    });

    test('returns false for instances with different props', () {
      const item1 = _SampleEquatable(1, 'Item');
      const item2 = _SampleEquatable(2, 'Item');

      expect(item1 == item2, isFalse);
    });

    test(
      'returns false when compared to non-NanoEquatable or different types',
      () {
        const item = _SampleEquatable(1, 'Item');
        const another = _AnotherEquatable(1, 'Item');

        expect((item as Object) == 'string', isFalse);
        expect(item == another, isFalse);
      },
    );

    test('default props list is empty', () {
      const base = NanoEquatable();
      expect(base.props, isEmpty);
      expect(base.hashCode, equals(Object.hashAll([])));
    });

    test('compares lists, sets and maps by their content', () {
      _SampleCollections sample(String tag) => _SampleCollections(
        list: [tag, 'b'],
        set: {tag, 'b'},
        map: {
          'tags': [tag, 'b'],
        },
        items: [_SampleEquatable(1, tag)],
      );

      expect(sample('a'), sample('a'));
      expect(sample('a').hashCode, sample('a').hashCode);
      expect(sample('a'), isNot(sample('c')));
    });

    test('the order matters in a list, not in a set', () {
      expect(
        _SampleCollections(list: ['a', 'b'].toList()),
        isNot(_SampleCollections(list: ['b', 'a'].toList())),
      );
      expect(
        _SampleCollections(set: {'a', 'b'}.toSet()),
        _SampleCollections(set: {'b', 'a'}.toSet()),
      );
    });
  });
}

class _SampleCollections extends NanoEquatable {
  const _SampleCollections({
    this.list = const [],
    this.set = const {},
    this.map = const {},
    this.items = const [],
  });

  final List<String> list;
  final Set<String> set;
  final Map<String, List<String>> map;
  final List<_SampleEquatable> items;

  @override
  List<Object?> get props => [list, set, map, items];
}
