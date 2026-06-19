import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibecraft/core/constants/app_constants.dart';
import 'package:vibecraft/core/di/injection_container.dart';
import 'package:vibecraft/domain/repositories/auth_repository.dart';
import 'package:vibecraft/l10n/app_localizations.dart';
import 'package:vibecraft/presentation/auth/auth_cubit.dart';
import 'package:vibecraft/presentation/splash/splash_screen.dart';

class _FakeAuthRepository implements AuthRepository {
  @override
  String? get currentUserId => null;

  @override
  Future<String> signInAnonymously() async => 'uid-123';

  @override
  Future<void> syncLocale(String localeCode) async {}
}

const _onboardingKey = Key('onboarding-page');
const _homeKey = Key('home-page');

Widget _harness() {
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
      GoRoute(
        path: '/onboarding',
        builder: (_, __) => const Scaffold(key: _onboardingKey),
      ),
      GoRoute(
        path: '/home',
        builder: (_, __) => const Scaffold(key: _homeKey),
      ),
    ],
  );

  return BlocProvider<AuthCubit>(
    create: (_) => AuthCubit(_FakeAuthRepository()),
    child: MaterialApp.router(
      routerConfig: router,
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    ),
  );
}

/// Pumps past the splash's brand pause and lets the redirect settle. The splash
/// has looping animations, so we can't use pumpAndSettle — advance explicitly.
Future<void> _bootSplash(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 2));
  await tester.pump();
  await tester.pump();
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    sl.registerSingleton<SharedPreferences>(prefs);
  });

  tearDown(() => sl.reset());

  testWidgets('routes to onboarding when not yet completed', (tester) async {
    final prefs = sl<SharedPreferences>();
    await prefs.setBool(StorageConstants.onboardingCompleted, false);

    await tester.pumpWidget(_harness());
    await _bootSplash(tester);

    expect(find.byKey(_onboardingKey), findsOneWidget);
    expect(find.byKey(_homeKey), findsNothing);
  });

  testWidgets('routes to home once onboarding is completed', (tester) async {
    final prefs = sl<SharedPreferences>();
    await prefs.setBool(StorageConstants.onboardingCompleted, true);

    await tester.pumpWidget(_harness());
    await _bootSplash(tester);

    expect(find.byKey(_homeKey), findsOneWidget);
    expect(find.byKey(_onboardingKey), findsNothing);
  });
}
