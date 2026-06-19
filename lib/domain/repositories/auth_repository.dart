/// Owns the (anonymous) session lifecycle.
///
/// The app never shows a login screen (MASTER_PLAN K3): a silent anonymous
/// session is established at launch. The Firebase implementation wraps
/// `FirebaseAuth`; the mock returns a stable fake uid so the demo path runs
/// without a backend — same contract, swapped in DI ([Env.useFirebase]).
abstract interface class AuthRepository {
  /// Current session's uid, or null if there is no session yet.
  String? get currentUserId;

  /// Ensure an anonymous session exists and return its uid. Idempotent:
  /// returns the existing uid when already signed in.
  Future<String> signInAnonymously();

  /// Best-effort: seed `profiles/{uid}.locale` from the device locale so the
  /// backend can localize pushes. No-op without a backend.
  Future<void> syncLocale(String localeCode);
}
