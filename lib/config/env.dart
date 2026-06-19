/// Ortam değişkenlerini merkezi noktadan yönetir.
/// Değerleri --dart-define ile geçir.
///
/// Kullanım:
///   flutter run --dart-define=API_BASE_URL=https://api.example.com
class Env {
  Env._();

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.example.com',
  );

  // Supabase (opsiyonel)
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL', defaultValue: '');
  static const String supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: '');

  // ── Firebase (Plan 02) ───────────────────────────────────────────────────
  /// Master switch: mock repositories (default, demo-critical path) vs. the
  /// Firestore + Functions implementations. Flip on to run against the emulator:
  ///   flutter run --dart-define=USE_FIREBASE=true
  static const bool useFirebase = bool.fromEnvironment('USE_FIREBASE', defaultValue: false);

  /// When [useFirebase], point the SDKs at the Local Emulator Suite instead of
  /// production. Android emulators reach the host loopback via 10.0.2.2.
  static const bool useFirebaseEmulator =
      bool.fromEnvironment('USE_FIREBASE_EMULATOR', defaultValue: true);

  /// Emulator host (override for Android emulator: --dart-define=FIREBASE_EMULATOR_HOST=10.0.2.2).
  static const String firebaseEmulatorHost =
      String.fromEnvironment('FIREBASE_EMULATOR_HOST', defaultValue: '127.0.0.1');

  // Ports mirror firebase.json.
  static const int authEmulatorPort = 9099;
  static const int firestoreEmulatorPort = 8080;
  static const int functionsEmulatorPort = 5001;
  static const String functionsRegion = 'europe-west1';
}
