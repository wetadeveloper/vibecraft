import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/utils/app_logger.dart';
import '../../domain/repositories/auth_repository.dart';

/// [AuthRepository] backed by FirebaseAuth + Functions.
///
/// `signInAnonymously` formalizes the provisional sign-in that Plan 02 placed
/// in `main()`. `syncLocale` calls the `setLocale` callable (all profile writes
/// are server-side per `firestore.rules`).
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth, this._functions);

  final FirebaseAuth _auth;
  final FirebaseFunctions _functions;

  @override
  String? get currentUserId => _auth.currentUser?.uid;

  @override
  Future<String> signInAnonymously() async {
    final existing = _auth.currentUser;
    if (existing != null) {
      try {
        // Validate the persisted session before reusing it. iOS keeps the
        // Firebase user in the Keychain across app uninstalls, so a user left
        // over from a prior emulator run (or another project) survives and is
        // invalid against prod — every callable would then fail with
        // `unauthenticated`. Force-refresh the ID token; reuse only if it still
        // resolves, otherwise drop the stale session and sign in fresh.
        await existing.getIdToken(true);
        return existing.uid;
      } on FirebaseAuthException catch (e) {
        AppLogger.warning('auth', 'stale session dropped: ${e.code}');
        await _auth.signOut();
      }
    }
    final cred = await _auth.signInAnonymously();
    return cred.user!.uid;
  }

  @override
  Future<void> syncLocale(String localeCode) async {
    try {
      await _functions
          .httpsCallable('setLocale')
          .call<Map<String, dynamic>>({'locale': localeCode});
    } on FirebaseFunctionsException catch (e) {
      // Non-fatal: the profile keeps onUserCreate's default locale.
      AppLogger.warning('auth', 'setLocale failed: ${e.code}');
    }
  }
}
