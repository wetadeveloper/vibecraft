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
import 'package:vibecraft/presentation/profile/profile_screen.dart';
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
      home: const Scaffold(body: ProfileScreen()),
    ),
  );
}

void main() {
  testWidgets('editing the name updates the profile header', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final profiles = MockProfileRepository();
    final repo = MockGenerationRepository(profiles);
    final studio = StudioCubit(repo, profiles);
    addTearDown(() async {
      await studio.close();
      repo.dispose();
      profiles.dispose();
    });

    await tester.pumpWidget(await _harness(prefs, studio));
    await tester.pump();

    // Open the edit dialog, type a new name, and save.
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Furkan');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(profiles.current.displayName, 'Furkan');
    expect(find.text('Furkan'), findsOneWidget);
  });

  testWidgets('cancelling the dialog leaves the name unchanged',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final profiles = MockProfileRepository();
    final repo = MockGenerationRepository(profiles);
    final studio = StudioCubit(repo, profiles);
    addTearDown(() async {
      await studio.close();
      repo.dispose();
      profiles.dispose();
    });

    final original = profiles.current.displayName;

    await tester.pumpWidget(await _harness(prefs, studio));
    await tester.pump();

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Throwaway');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(profiles.current.displayName, original);
  });
}
