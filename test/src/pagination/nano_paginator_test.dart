import 'package:flutter_test/flutter_test.dart';
import 'package:nano_core/nano_core.dart';

void main() {
  group('NanoPaginator.nextPage', () {
    test('replaces the items and stops at the last page', () async {
      const pages = [
        ['a', 'b'],
        ['c', 'd'],
        ['e'],
      ];
      var requests = 0;
      final paginator = NanoPaginator<String>(
        fetcher: (_) => pages[requests++],
        initialPagination: const NanoOffsetPagination(pageSize: 2),
      );
      addTearDown(paginator.dispose);
      await paginator.loadFirstPage();

      await paginator.nextPage();
      expect(paginator.items, ['c', 'd']);
      expect(paginator.currentPage, 2);

      await paginator.nextPage();
      expect(paginator.items, ['e']);
      expect(paginator.hasNext, isFalse);

      await paginator.nextPage();
      expect(paginator.currentPage, 3);
      expect(requests, 3);
    });

    test('follows the cursor, and loadNextPage still appends', () async {
      final cursors = <Object?>[];
      final paginator = NanoPaginator<int>(
        fetcher: (pagination) {
          cursors.add(pagination.toQueryParams()['cursor']);
          return NanoPaginatedResult<int>(
            items: [cursors.length],
            hasNext: true,
            nextCursor: 'c${cursors.length}',
          );
        },
        initialPagination: const NanoCursorPagination(limit: 1),
      );
      addTearDown(paginator.dispose);
      await paginator.loadFirstPage();

      await paginator.nextPage();
      expect(paginator.items, [2]);

      await paginator.loadNextPage();
      expect(paginator.items, [2, 3]);
      expect(cursors, [null, 'c1', 'c2']);
    });
  });
}
