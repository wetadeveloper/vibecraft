import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibecraft/core/language/language_cubit.dart';
import 'package:vibecraft/core/theme/theme_cubit.dart';
import 'package:vibecraft/data/repositories/mock_generation_repository.dart';
import 'package:vibecraft/data/repositories/mock_profile_repository.dart';
import 'package:vibecraft/l10n/app_localizations.dart';
import 'package:vibecraft/presentation/paywall/paywall_screen.dart';
import 'package:vibecraft/presentation/studio/studio_cubit.dart';

Future<Widget> _harness(SharedPreferences prefs, StudioCubit studio) async {
  return MultiBlocProvider(
    providers: [
      BlocProvider<StudioCubit>.value(value: studio),
      BlocProvider<ThemeCubit>(create: (_) => ThemeCubit(prefs)),
      BlocProvider<LanguageCubit>(create: (_) => LanguageCubit(prefs)),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const PaywallScreen(),
    ),
  );
}

void main() {
  Future<(SharedPreferences, MockProfileRepository, MockGenerationRepository, StudioCubit)>
      setUpStudio(WidgetTester tester, {int credits = 0}) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final profiles = MockProfileRepository(credits: credits);
    final repo = MockGenerationRepository(profiles);
    final studio = StudioCubit(repo, profiles);
    addTearDown(() async {
      await studio.close();
      repo.dispose();
      profiles.dispose();
    });
    await tester.pumpWidget(await _harness(prefs, studio));
    await tester.pump();
    return (prefs, profiles, repo, studio);
  }

  testWidgets('subscription tab → "Go Pro" grants Pro and shows the success state',
      (tester) async {
    final (_, profiles, _, _) = await setUpStudio(tester);

    expect(find.text('Unlimited generation'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Go Pro'));
    await tester.pumpAndSettle();

    expect(profiles.current.isPro, isTrue);
    expect(find.text('Pro is active.'), findsOneWidget);
    expect(find.text('Unlimited credits'), findsOneWidget);
  });

  testWidgets('credit-pack tab → buying the 30-pack adds credits and confirms',
      (tester) async {
    final (_, profiles, _, _) = await setUpStudio(tester, credits: 0);

    await tester.scrollUntilVisible(
      find.text('Credit pack'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Credit pack'));
    await tester.pumpAndSettle();

    // Default selected pack is the 30-credit best-value option.
    await tester.tap(find.widgetWithText(FilledButton, 'Get 30 credits · ₺249'));
    await tester.pumpAndSettle();

    expect(profiles.current.credits, 30);
    expect(profiles.current.isPro, isFalse);
    expect(find.text('Your credits are ready.'), findsOneWidget);
  });

  testWidgets('close button pops the paywall', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final profiles = MockProfileRepository(credits: 0);
    final repo = MockGenerationRepository(profiles);
    final studio = StudioCubit(repo, profiles);
    addTearDown(() async {
      await studio.close();
      repo.dispose();
      profiles.dispose();
    });

    // Push the paywall over a host page so there is something to pop back to.
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<StudioCubit>.value(value: studio),
          BlocProvider<ThemeCubit>(create: (_) => ThemeCubit(prefs)),
          BlocProvider<LanguageCubit>(create: (_) => LanguageCubit(prefs)),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const PaywallScreen()),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Go Pro'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Go Pro'), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });
}
