import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nano_core/nano_core.dart';

void main() {
  group('NanoCommand running again before the answer', () {
    late Map<String, Completer<String>> answers;
    late List<String> calls;
    late NanoCommand1<String, String> command;

    setUp(() {
      answers = {};
      calls = [];
      command = NanoCommand1(
        (argument) => (answers[argument] = Completer()).future,
        onSuccess: (result) => calls.add('success $result'),
        onError: (error) => calls.add('error $error'),
      );
    });

    void run(String argument) => unawaited(command.run(argument));

    Future<void> succeed(String argument) async {
      answers[argument]!.complete(argument);
      await pumpEventQueue();
    }

    Future<void> fail(String argument) async {
      answers[argument]!.completeError(argument);
      await pumpEventQueue();
    }

    test('an old answer that arrives late does not replace the new', () async {
      run('a');
      run('ab');
      await succeed('ab');
      await succeed('a');

      expect(command.value, isA<LoadedState<String>>());
      expect(command.value.data, 'ab');
    });

    test('keeps loading until the answer of the last run', () async {
      run('a');
      run('ab');
      await succeed('a');
      expect(command.value, isA<LoadingState<String>>());

      await succeed('ab');
      expect(command.value.data, 'ab');
    });

    test('an old error that arrives late does not replace the new', () async {
      run('a');
      run('ab');
      await succeed('ab');
      await fail('a');

      expect(command.value, isA<LoadedState<String>>());
      expect(command.value.data, 'ab');
    });

    test('keeps the error of the last run', () async {
      run('a');
      run('ab');
      await fail('ab');
      await succeed('a');

      expect(command.value, isA<ErrorState<String>>());
    });

    test('callbacks run for every run', () async {
      run('item1');
      run('item2');
      await fail('item1');
      await succeed('item2');

      expect(calls, ['error item1', 'success item2']);
    });

    test('NanoCommand0 also shows only the last run', () async {
      final runs = <Completer<String>>[];
      final refresh = NanoCommand0<String>(() {
        runs.add(Completer());
        return runs.last.future;
      });
      unawaited(refresh.run());
      unawaited(refresh.run());
      runs.last.complete('new');
      await pumpEventQueue();
      runs.first.complete('old');
      await pumpEventQueue();

      expect(refresh.value.data, 'new');
    });

    test('an answer after dispose does not throw', () async {
      final success = command.run('a');
      final failure = command.run('b');
      command.dispose();
      await succeed('a');
      await fail('b');

      await expectLater(Future.wait([success, failure]), completes);
      expect(calls, ['success a', 'error b']);
    });

    test('running after dispose does not throw', () async {
      command.dispose();
      final running = command.run('a');
      await succeed('a');

      await expectLater(running, completes);
    });
  });
}
