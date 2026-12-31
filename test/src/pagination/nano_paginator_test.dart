import 'dart:async';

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

  group('NanoPaginator when a page fails', () {
    late List<int> requested;
    late NanoPaginator<String> paginator;

    setUp(() {
      requested = [];
      paginator = NanoPaginator<String>(
        fetcher: (pagination) {
          final page = (pagination as NanoOffsetPagination).page;
          requested.add(page);
          if (requested.length == 2) throw StateError('offline');
          return NanoPaginatedResult(items: ['page $page'], hasNext: page < 3);
        },
      );
    });

    tearDown(() => paginator.dispose());

    test('loadNextPage asks for the same page again', () async {
      await paginator.loadFirstPage();
      await paginator.loadNextPage();
      expect(paginator.error, isStateError);

      await paginator.loadNextPage();
      expect(requested, [1, 2, 2]);
      expect(paginator.items, ['page 1', 'page 2']);
      expect(paginator.error, isNull);
    });

    test('goToPage keeps the page of the items on the screen', () async {
      await paginator.loadFirstPage();
      await paginator.goToPage(3);

      expect(paginator.currentPage, 1);
      expect(paginator.items, ['page 1']);
    });

    test('changePageSize keeps the size of the items on the screen', () async {
      await paginator.loadFirstPage();
      await paginator.changePageSize(50);

      expect(paginator.pageSize, 20);
    });
  });

  group('NanoPaginator with an answer that arrives late', () {
    late List<Completer<List<String>>> answers;
    late NanoPaginator<String> paginator;

    setUp(() {
      answers = [];
      paginator = NanoPaginator<String>(
        fetcher: (_) {
          answers.add(Completer());
          return answers.last.future;
        },
        initialPagination: const NanoOffsetPagination(pageSize: 1),
      );
    });

    test('keeps the items of the last load', () async {
      final first = paginator.loadFirstPage();
      final second = paginator.refresh();
      answers[1].complete(['new']);
      await second;
      answers[0].complete(['old']);
      await first;

      expect(paginator.items, ['new']);
    });

    test('does not append a next page of the previous filter', () async {
      final first = paginator.loadFirstPage();
      answers[0].complete(['old 1']);
      await first;
      final next = paginator.loadNextPage();
      final refreshed = paginator.refresh();
      answers[2].complete(['new 1']);
      await refreshed;
      answers[1].complete(['old 2']);
      await next;

      expect(paginator.items, ['new 1']);
      expect(paginator.currentPage, 1);
      expect(paginator.isLoadingNext, isFalse);
    });

    test('ignores it after clear', () async {
      final first = paginator.loadFirstPage();
      paginator.clear();
      answers[0].complete(['old']);
      await first;

      expect(paginator.items, isEmpty);
      expect(paginator.isLoading, isFalse);
    });

    test('ignores it after dispose', () async {
      final first = paginator.loadFirstPage();
      paginator.dispose();
      answers[0].complete(['old']);

      await expectLater(first, completes);
    });
  });

  group('NanoPaginator.onError', () {
    test('receives each failure once, with the paginator ready', () async {
      final failure = StateError('offline');
      final received = <Object>[];
      late final NanoPaginator<String> paginator;
      paginator = NanoPaginator<String>(
        fetcher: (_) async => throw failure,
        onError: (error) {
          received.add(error);
          expect(paginator.error, error);
          expect(paginator.isLoading || paginator.isLoadingNext, isFalse);
        },
      );
      addTearDown(paginator.dispose);

      await paginator.loadFirstPage();
      await paginator.loadNextPage();
      await paginator.goToPage(3);

      expect(received, [failure, failure, failure]);
    });

    test('does not receive the failure of an old load', () async {
      final answers = <Completer<List<String>>>[];
      final received = <Object>[];
      final paginator = NanoPaginator<String>(
        fetcher: (_) {
          answers.add(Completer());
          return answers.last.future;
        },
        onError: received.add,
      );

      final replaced = paginator.loadFirstPage();
      final last = paginator.refresh();
      answers[0].completeError(StateError('offline'));
      answers[1].complete(['new']);
      await Future.wait([replaced, last]);

      final closed = paginator.refresh();
      paginator.dispose();
      answers[2].completeError(StateError('offline'));
      await closed;

      expect(received, isEmpty);
    });
  });

  group('NanoPaginator end of the list', () {
    test('a full last page without nextCursor is not repeated', () async {
      final paginator = NanoPaginator<String>(
        fetcher: (pagination) => pagination.toQueryParams()['cursor'] == null
            ? const NanoPaginatedResult(items: ['a'], nextCursor: 'c2')
            : const NanoPaginatedResult(items: ['b']),
        initialPagination: const NanoCursorPagination(limit: 1),
      );
      addTearDown(paginator.dispose);
      await paginator.loadFirstPage();
      await paginator.loadNextPage();
      await paginator.loadNextPage();

      expect(paginator.items, ['a', 'b']);
      expect(paginator.hasNext, isFalse);
    });

    test('a fetcher that keeps its own cursor still loads more', () async {
      final pages = [
        ['a'],
        ['b'],
        <String>[],
      ];
      final paginator = NanoPaginator<String>(
        fetcher: (_) => pages.removeAt(0),
        initialPagination: const NanoCursorPagination(limit: 1),
      );
      addTearDown(paginator.dispose);
      await paginator.loadFirstPage();
      await paginator.loadNextPage();
      expect(paginator.hasNext, isTrue);

      await paginator.loadNextPage();
      expect(paginator.items, ['a', 'b']);
      expect(paginator.hasNext, isFalse);
    });

    test('an empty page ends the list even when hasNext is true', () async {
      final paginator = NanoPaginator<String>(
        fetcher: (_) => const NanoPaginatedResult(items: [], hasNext: true),
      );
      addTearDown(paginator.dispose);
      await paginator.loadFirstPage();

      expect(paginator.hasNext, isFalse);
    });
  });
}
