import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../config/env.dart';
import '../../data/repositories/firebase_auth_repository.dart';
import '../../data/repositories/firestore_challenge_repository.dart';
import '../../data/repositories/firestore_generation_repository.dart';
import '../../data/repositories/firestore_profile_repository.dart';
import '../../data/repositories/firestore_shared_repository.dart';
import '../../data/repositories/mock_auth_repository.dart';
import '../../data/repositories/mock_challenge_repository.dart';
import '../../data/repositories/mock_generation_repository.dart';
import '../../data/repositories/mock_profile_repository.dart';
import '../../data/repositories/mock_shared_repository.dart';
import '../../data/services/firebase_push_service.dart';
import '../../data/services/noop_push_service.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/challenge_repository.dart';
import '../../domain/repositories/generation_repository.dart';
import '../../domain/repositories/profile_repository.dart';
import '../../domain/repositories/shared_repository.dart';
import '../../domain/services/push_service.dart';
import '../../presentation/auth/auth_cubit.dart';
import '../../presentation/player/player_cubit.dart';
import '../../presentation/studio/studio_cubit.dart';
import '../language/language_cubit.dart';
import '../network/api_client.dart';
import '../storage/token_manager.dart';
import '../theme/theme_cubit.dart';

final sl = GetIt.instance;

/// Initialize all dependencies.
/// Called once in main() before runApp().
///
/// Registration order:
///   1. External services (HTTP, SharedPreferences, secure storage)
///   2. Data Sources (Remote / Local)
///   3. Repositories
///   4. Use Cases
///   5. Cubits (registerFactory for feature cubits)
Future<void> init() async {
  // ── 1. External ──────────────────────────────────────────

  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);

  final tokenManager = await TokenManager.getInstance();
  sl.registerLazySingleton<TokenManager>(() => tokenManager);

  final apiClient = ApiClient(baseUrl: Env.apiBaseUrl);
  apiClient.enableAuth(tokenManager);
  sl.registerLazySingleton<ApiClient>(() => apiClient);

  // ── 2 & 3. Data Sources + Repositories ───────────────────
  // Env.useFirebase picks the backend; the rest of the app only sees the
  // ProfileRepository / GenerationRepository interfaces (Plan 02 swap goal).
  if (Env.useFirebase) {
    _registerFirebaseRepositories();
  } else {
    _registerMockRepositories();
  }

  // ── 4. Use Cases ─────────────────────────────────────────

  // ── 5. Cubits ────────────────────────────────────────────

  // App-wide singletons.
  sl.registerLazySingleton(() => ThemeCubit(sl<SharedPreferences>()));
  sl.registerLazySingleton(() => LanguageCubit(sl<SharedPreferences>()));
  sl.registerLazySingleton(() => AuthCubit(sl<AuthRepository>()));
  sl.registerLazySingleton(
    () => StudioCubit(sl<GenerationRepository>(), sl<ProfileRepository>()),
  );
  sl.registerLazySingleton(() => PlayerCubit());
}

/// In-memory demo backend (default). Seeds one finished track + 2/3 credits so
/// Home opens in the rich "full" state (design screen 04). Real users start 3/3.
void _registerMockRepositories() {
  final profileRepo = MockProfileRepository(credits: 2, totalCreations: 1);
  final generationRepo = MockGenerationRepository(profileRepo)..seedDemo();

  sl.registerLazySingleton<AuthRepository>(() => MockAuthRepository());
  sl.registerLazySingleton<PushService>(() => const NoopPushService());
  sl.registerLazySingleton<ProfileRepository>(() => profileRepo);
  sl.registerLazySingleton<GenerationRepository>(() => generationRepo);
  sl.registerLazySingleton<SharedRepository>(
    () => MockSharedRepository(generationRepo),
  );
  sl.registerLazySingleton<ChallengeRepository>(
    () => const MockChallengeRepository(),
  );
}

/// Firestore + Functions backend (Env.useFirebase). Emulator connection +
/// anonymous sign-in are handled in main() before init() runs.
void _registerFirebaseRepositories() {
  final firestore = FirebaseFirestore.instance;
  final auth = FirebaseAuth.instance;
  final functions = FirebaseFunctions.instanceFor(region: Env.functionsRegion);

  sl.registerLazySingleton<AuthRepository>(
    () => FirebaseAuthRepository(auth, functions),
  );
  sl.registerLazySingleton<PushService>(
    () => FirebasePushService(FirebaseMessaging.instance, functions),
  );
  sl.registerLazySingleton<ProfileRepository>(
    () => FirestoreProfileRepository(firestore, auth, functions),
  );
  sl.registerLazySingleton<GenerationRepository>(
    () => FirestoreGenerationRepository(firestore, functions, auth),
  );
  sl.registerLazySingleton<SharedRepository>(
    () => FirestoreSharedRepository(firestore),
  );
  sl.registerLazySingleton<ChallengeRepository>(
    () => FirestoreChallengeRepository(firestore),
  );
}
