import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nano_core/nano_core.dart';

class _User extends NanoUserSession {
  const _User(this.id, {super.roles});

  final String id;

  @override
  List<Object?> get props => [...super.props, id];
}

class _MemoryStorage extends NanoStorage {
  final Map<String, dynamic> _data = {};

  @override
  T? get<T>(String key) => _data[key] as T?;

  @override
  void set<T>(String key, T value) => _data[key] = value;

  @override
  void delete(String key) => _data.remove(key);

  @override
  void clear({String? prefix}) => _data.clear();

  @override
  bool has(String key) => _data.containsKey(key);
}

class _AuthRepository extends NanoAuthRepository<_User> {
  _AuthRepository() : super(storage: _MemoryStorage());

  Future<_User?> Function() answer = () async => const _User('ana');

  @override
  Future<_User?> fetchSession() => answer();
}

void main() {
  group('NanoUserSession', () {
    const user = _User('ana', roles: {'manager', 'seller'});

    test('answers about its roles', () {
      expect(user.hasRole('manager'), isTrue);
      expect(user.hasRole('admin'), isFalse);
      expect(user.hasAllRoles({'manager', 'seller'}), isTrue);
      expect(user.hasAllRoles({'manager', 'admin'}), isFalse);
      expect(user.hasAnyRoles({'manager', 'admin'}), isTrue);
      expect(user.hasAnyRoles({'admin'}), isFalse);
    });

    test('has no roles when the server sends none', () {
      expect(const _User('ana').hasRole('manager'), isFalse);
    });

    test('is equal with the same roles in another order', () {
      expect(user, const _User('ana', roles: {'seller', 'manager'}));
      expect(user, isNot(const _User('ana', roles: {'manager'})));
    });
  });

  group('NanoAuthRepository.session', () {
    late _AuthRepository repository;

    setUp(() => repository = _AuthRepository());

    test('isSignedIn is false, then null, then true', () async {
      expect(repository.isSignedIn, isFalse);

      repository.saveToken('jwt');
      expect(repository.isSignedIn, isNull);
      expect(repository.session, isNull);

      await repository.restoreSession();
      expect(repository.isSignedIn, isTrue);
      expect(repository.session, const _User('ana'));
    });

    test('clearSession forgets the user', () async {
      repository.saveToken('jwt');
      await repository.restoreSession();
      repository.clearSession();

      expect(repository.isSignedIn, isFalse);
      expect(repository.session, isNull);
    });

    test('drops an answer that arrives after the sign-out', () async {
      final answer = Completer<_User?>();
      repository
        ..answer = (() => answer.future)
        ..saveToken('jwt');
      final restoring = repository.restoreSession();
      repository.clearSession();
      answer.complete(const _User('ana'));

      expect(await restoring, isNull);
      expect(repository.session, isNull);
    });

    test('a late answer never replaces the next user', () async {
      final late = Completer<_User?>();
      repository
        ..answer = (() => late.future)
        ..saveToken('ana-jwt');
      final restoring = repository.restoreSession();

      repository
        ..clearSession()
        ..answer = (() async => const _User('bob'))
        ..saveToken('bob-jwt');
      await repository.restoreSession();
      late.complete(const _User('ana'));
      await restoring;

      expect(repository.session, const _User('bob'));
    });

    test('keeps the user when loading again fails', () async {
      repository.saveToken('jwt');
      await repository.restoreSession();
      repository.answer = () async =>
          throw const NanoHttpError(message: 'Down', statusCode: 500);

      await expectLater(
        repository.restoreSession(),
        throwsA(isA<NanoHttpError>()),
      );
      expect(repository.session, const _User('ana'));
    });
  });
}
