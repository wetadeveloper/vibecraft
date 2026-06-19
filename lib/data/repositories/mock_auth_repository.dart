import '../../domain/repositories/auth_repository.dart';

/// In-memory [AuthRepository] for the demo (no backend). Hands out a stable
/// fake uid so repositories that key off the session work unchanged.
class MockAuthRepository implements AuthRepository {
  MockAuthRepository({this.uid = 'mock-uid'});

  final String uid;
  String? _current;

  @override
  String? get currentUserId => _current;

  @override
  Future<String> signInAnonymously() async => _current ??= uid;

  @override
  Future<void> syncLocale(String localeCode) async {
    // No backend in the demo path.
  }
}
