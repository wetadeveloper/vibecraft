import 'package:flutter_test/flutter_test.dart';
import 'package:vibecraft/domain/repositories/auth_repository.dart';
import 'package:vibecraft/presentation/auth/auth_cubit.dart';

/// Hand-written fake (no mocking package in the project).
class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({this.existing, this.failSignIn = false});

  String? existing;
  bool failSignIn;
  int signInCalls = 0;
  String? syncedLocale;

  @override
  String? get currentUserId => existing;

  @override
  Future<String> signInAnonymously() async {
    signInCalls++;
    if (failSignIn) throw Exception('offline');
    return existing ??= 'uid-123';
  }

  @override
  Future<void> syncLocale(String localeCode) async {
    syncedLocale = localeCode;
  }
}

/// Awaits the cubit's session to settle (authenticated or error).
Future<void> _settle(AuthCubit cubit) async {
  if (!cubit.state.isResolved) {
    await cubit.stream.firstWhere((s) => s.isResolved);
  }
  await Future<void>.microtask(() {});
}

void main() {
  group('AuthCubit', () {
    test('signs in anonymously when there is no session', () async {
      final repo = _FakeAuthRepository();
      final cubit = AuthCubit(repo);

      await _settle(cubit);

      expect(cubit.state.status, AuthStatus.authenticated);
      expect(cubit.state.uid, 'uid-123');
      expect(repo.signInCalls, 1);
      addTearDown(cubit.close);
    });

    test('reuses an existing session (validation delegated to the repository)', () async {
      final repo = _FakeAuthRepository(existing: 'returning-uid');
      final cubit = AuthCubit(repo);

      await _settle(cubit);

      expect(cubit.state.status, AuthStatus.authenticated);
      expect(cubit.state.uid, 'returning-uid');
      // The cubit always delegates; the repository decides whether to reuse the
      // persisted session or re-authenticate (it validates the token there).
      expect(repo.signInCalls, 1);
      addTearDown(cubit.close);
    });

    test('syncs the device locale after authenticating', () async {
      final repo = _FakeAuthRepository();
      final cubit = AuthCubit(repo);

      await _settle(cubit);

      expect(repo.syncedLocale, anyOf('tr', 'en'));
      addTearDown(cubit.close);
    });

    test('emits error when sign-in fails', () async {
      final repo = _FakeAuthRepository(failSignIn: true);
      final cubit = AuthCubit(repo);

      await _settle(cubit);

      expect(cubit.state.status, AuthStatus.error);
      expect(cubit.state.uid, isNull);
      addTearDown(cubit.close);
    });
  });
}
