import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:vibecraft/l10n/app_localizations.dart';

import 'config/env.dart';
import 'core/di/injection_container.dart' as di;
import 'firebase_options.dart';
import 'core/language/language_cubit.dart';
import 'core/routes/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'core/utils/app_logger.dart';
import 'presentation/auth/auth_cubit.dart';
import 'presentation/common/push_listener.dart';
import 'presentation/player/player_cubit.dart';
import 'presentation/studio/studio_cubit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase backend is opt-in (Plan 02). Default demo path stays mock-only.
  //   flutter run --dart-define=USE_FIREBASE=true   (emulator suite)
  if (Env.useFirebase) {
    await _bootstrapFirebase();
  }
  await di.init();

  AppLogger.info('main', 'App started');

  runApp(const MyApp());
}

/// Initialize Firebase and, when enabled, point every SDK at the Local Emulator
/// Suite. Anonymous sign-in is no longer done here — [AuthCubit] owns the
/// session (K3), so the splash can gate its first route on it.
Future<void> _bootstrapFirebase() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  if (Env.useFirebaseEmulator) {
    final host = Env.firebaseEmulatorHost;
    FirebaseFirestore.instance.useFirestoreEmulator(host, Env.firestoreEmulatorPort);
    await FirebaseAuth.instance.useAuthEmulator(host, Env.authEmulatorPort);
    FirebaseFunctions.instanceFor(region: Env.functionsRegion).useFunctionsEmulator(host, Env.functionsEmulatorPort);
  }

  AppLogger.info('main', 'Firebase ready (emulator=${Env.useFirebaseEmulator})');
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => di.sl<ThemeCubit>()),
        BlocProvider(create: (_) => di.sl<LanguageCubit>()),
        BlocProvider(create: (_) => di.sl<AuthCubit>()),
        BlocProvider(create: (_) => di.sl<StudioCubit>()),
        BlocProvider(create: (_) => di.sl<PlayerCubit>()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, themeState) {
          return BlocBuilder<LanguageCubit, LanguageState>(
            builder: (context, languageState) {
              return MaterialApp.router(
                title: 'vibecraft',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.light,
                darkTheme: AppTheme.dark,
                themeMode: themeState.themeMode,
                locale: languageState.effectiveLocale,
                routerConfig: AppRouter.router,
                builder: (context, child) =>
                    PushListener(child: child ?? const SizedBox.shrink()),
                supportedLocales: AppLocalizations.supportedLocales,
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
              );
            },
          );
        },
      ),
    );
  }
}
