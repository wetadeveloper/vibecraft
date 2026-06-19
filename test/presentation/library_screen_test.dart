import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vibecraft/data/repositories/mock_profile_repository.dart';
import 'package:vibecraft/domain/entities/generation.dart';
import 'package:vibecraft/domain/entities/mood.dart';
import 'package:vibecraft/domain/repositories/generation_repository.dart';
import 'package:vibecraft/domain/services/cover_seed.dart';
import 'package:vibecraft/l10n/app_localizations.dart';
import 'package:vibecraft/presentation/home/widgets/home_widgets.dart';
import 'package:vibecraft/presentation/library/library_screen.dart';
import 'package:vibecraft/presentation/player/player_cubit.dart';
import 'package:vibecraft/presentation/studio/studio_cubit.dart';

/// Static repository so the Library renders a fixed catalogue without timers.
class _StaticGenerationRepository implements GenerationRepository {
  _StaticGenerationRepository(this._items);
  final List<Generation> _items;

  @override
  List<Generation> get current => _items;

  @override
  Stream<List<Generation>> watchAll() => Stream.value(_items);

  @override
  Future<Generation> startGeneration({
    required String prompt,
    required Mood mood,
  }) =>
      throw UnimplementedError();

  @override
  Future<bool> toggleFavorite(String id) => throw UnimplementedError();

  @override
  Future<String> shareGeneration(String id) => throw UnimplementedError();
}

Generation _ready(int i, Mood mood) => Generation(
      id: 'g$i',
      prompt: 'prompt $i',
      mood: mood,
      status: GenerationStatus.ready,
      coverSeed: CoverSeed.from('prompt $i', mood).value,
      createdAt: DateTime(2026, 1, 1).add(Duration(minutes: i)),
      title: 'Track $i',
      trackUrl: 'asset://demo/${mood.id}_$i.mp3',
      durationSec: 120 + i,
    );

Generation _queued(int i, Mood mood) => Generation(
      id: 'q$i',
      prompt: 'pending $i',
      mood: mood,
      status: GenerationStatus.queued,
      coverSeed: CoverSeed.from('pending $i', mood).value,
      createdAt: DateTime(2026, 1, 1).add(Duration(minutes: i)),
    );

Widget _harness(List<Generation> items) {
  final studio = StudioCubit(
    _StaticGenerationRepository(items),
    MockProfileRepository(),
  );
  return MultiBlocProvider(
    providers: [
      BlocProvider<StudioCubit>.value(value: studio),
      BlocProvider<PlayerCubit>(create: (_) => PlayerCubit()),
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
      home: const Scaffold(body: LibraryScreen()),
    ),
  );
}

/// Tall surface so the whole (small) grid builds — SliverGrid is lazy.
void _useTallSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(420, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('renders only ready tracks, ignoring in-flight jobs',
      (tester) async {
    _useTallSurface(tester);
    await tester.pumpWidget(_harness([
      _ready(0, Mood.chill),
      _ready(1, Mood.chill),
      _ready(2, Mood.energetic),
      _ready(3, Mood.energetic),
      _queued(4, Mood.lofi), // must not appear
    ]));
    await tester.pump();

    expect(find.byType(GenerationCard), findsNWidgets(4));
    expect(find.text('Track 0'), findsOneWidget);
    expect(find.text('pending 4'), findsNothing);
  });

  testWidgets('the mood filter narrows the grid', (tester) async {
    _useTallSurface(tester);
    await tester.pumpWidget(_harness([
      _ready(0, Mood.chill),
      _ready(1, Mood.chill),
      _ready(2, Mood.energetic),
    ]));
    await tester.pump();

    expect(find.byType(GenerationCard), findsNWidgets(3));

    // Tap the "energetic" filter chip (the card meta uses a combined
    // "{mood} · {duration}" string, so this matches only the chip).
    await tester.tap(find.text('energetic'));
    await tester.pump();

    expect(find.byType(GenerationCard), findsOneWidget);
    expect(find.text('Track 2'), findsOneWidget);
    expect(find.text('Track 0'), findsNothing);
  });

  testWidgets('shows the empty state when there are no ready tracks',
      (tester) async {
    _useTallSurface(tester);
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    await tester.pumpWidget(_harness([_queued(0, Mood.chill)]));
    await tester.pump();

    expect(find.byType(GenerationCard), findsNothing);
    expect(find.text(l10n.libraryEmpty), findsOneWidget);
  });
}
