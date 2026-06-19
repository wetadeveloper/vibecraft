import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibecraft/core/constants/app_constants.dart';
import 'package:vibecraft/core/di/injection_container.dart';
import 'package:vibecraft/l10n/app_localizations.dart';
import 'package:vibecraft/presentation/onboarding/onboarding_screen.dart';

const _homeKey = Key('home-page');

Widget _harness() {
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (_, __) => const OnboardingScreen()),
      GoRoute(
        path: '/home',
        builder: (_, __) => const Scaffold(key: _homeKey),
      ),
    ],
  );

  return MaterialApp.router(
    routerConfig: router,
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
  );
}

/// The onboarding hero + message stack is built for tall layouts and overflows
/// the default 800x600 test surface, so render it at a phone portrait size.
void _usePhonePortrait(WidgetTester tester) {
  tester.view.physicalSize = const Size(420, 1100);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

/// Settles the PageView swipe without using pumpAndSettle — the aurora and
/// spectrum heroes run looping controllers, so the tree never goes idle.
Future<void> _settlePage(WidgetTester tester) async {
  await tester.pump();
  // PageView swipe (350ms), then the CTA's AnimatedSwitcher cross-fade (200ms),
  // which only kicks off once the page flips the label.
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    sl.registerSingleton<SharedPreferences>(prefs);
  });

  tearDown(() => sl.reset());

  testWidgets('first page shows Continue and advances to the last page',
      (tester) async {
    _usePhonePortrait(tester);
    await tester.pumpWidget(_harness());
    await tester.pump();

    // Page 1: forward CTA + skip affordance.
    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('Start'), findsNothing);
    expect(find.text('Skip'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await _settlePage(tester);

    // Page 2 (last): CTA flips to Start, skip is gone, second message shows.
    expect(find.text('Start'), findsOneWidget);
    expect(find.text('Continue'), findsNothing);
    expect(find.text('In minutes,\nyour own sound'), findsOneWidget);
  });

  testWidgets('tapping Start writes the completed flag and routes home',
      (tester) async {
    _usePhonePortrait(tester);
    await tester.pumpWidget(_harness());
    await tester.pump();

    await tester.tap(find.text('Continue'));
    await _settlePage(tester);

    await tester.tap(find.text('Start'));
    await _settlePage(tester);

    expect(
      sl<SharedPreferences>().getBool(StorageConstants.onboardingCompleted),
      isTrue,
    );
    expect(find.byKey(_homeKey), findsOneWidget);
  });

  testWidgets('Skip writes the completed flag and routes home', (tester) async {
    _usePhonePortrait(tester);
    await tester.pumpWidget(_harness());
    await tester.pump();

    await tester.tap(find.text('Skip'));
    await _settlePage(tester);

    expect(
      sl<SharedPreferences>().getBool(StorageConstants.onboardingCompleted),
      isTrue,
    );
    expect(find.byKey(_homeKey), findsOneWidget);
  });
}
