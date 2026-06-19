import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vibecraft/data/repositories/mock_generation_repository.dart';
import 'package:vibecraft/data/repositories/mock_profile_repository.dart';
import 'package:vibecraft/domain/entities/generation.dart';
import 'package:vibecraft/domain/entities/mood.dart';
import 'package:vibecraft/domain/entities/profile.dart';
import 'package:vibecraft/domain/repositories/generation_repository.dart';

/// Walks the pipeline past both scheduled timers (processing @600ms, settle
/// @3200ms) so a job reaches its terminal status.
const _toProcessing = Duration(milliseconds: 600);
const _toTerminal = Duration(milliseconds: 2600);

void main() {
  group('startGeneration validation', () {
    test('rejects an invalid prompt without spending a credit', () async {
      final profiles = MockProfileRepository();
      final repo = MockGenerationRepository(profiles);
      addTearDown(repo.dispose);
      addTearDown(profiles.dispose);

      await expectLater(
        repo.startGeneration(prompt: 'ab', mood: Mood.chill),
        throwsA(
          isA<GenerationException>().having(
            (e) => e.reason,
            'reason',
            GenerationFailure.invalidPrompt,
          ),
        ),
      );
      expect(profiles.current.credits, Profile.startingCredits);
      expect(repo.current, isEmpty);
    });

    test('rejects when the user is out of credits', () async {
      final profiles = MockProfileRepository(credits: 0);
      final repo = MockGenerationRepository(profiles);
      addTearDown(repo.dispose);
      addTearDown(profiles.dispose);

      await expectLater(
        repo.startGeneration(prompt: 'a long enough prompt', mood: Mood.chill),
        throwsA(
          isA<GenerationException>().having(
            (e) => e.reason,
            'reason',
            GenerationFailure.noCredits,
          ),
        ),
      );
      expect(repo.current, isEmpty);
    });
  });

  test('happy path walks queued → processing → ready and counts the creation',
      () {
    fakeAsync((async) {
      final profiles = MockProfileRepository();
      final repo = MockGenerationRepository(profiles, failWhen: (_, __) => false);

      final seen = <GenerationStatus>[];
      final sub = repo.watchAll().listen((items) {
        if (items.isNotEmpty) seen.add(items.first.status);
      });
      async.flushMicrotasks(); // activate the broadcast subscription

      repo.startGeneration(prompt: 'sunset drive', mood: Mood.energetic);
      async.flushMicrotasks();

      expect(repo.current.single.status, GenerationStatus.queued);
      expect(profiles.current.credits, Profile.startingCredits - 1);

      async.elapse(_toProcessing);
      expect(repo.current.single.status, GenerationStatus.processing);

      async.elapse(_toTerminal);
      final g = repo.current.single;
      expect(g.status, GenerationStatus.ready);
      expect(g.title, isNotNull);
      expect(g.trackUrl, isNotNull);
      expect(g.durationSec, isNotNull);
      expect(g.error, isNull);

      // Credit stays spent; one successful creation recorded.
      expect(profiles.current.credits, Profile.startingCredits - 1);
      expect(profiles.current.totalCreations, 1);

      expect(seen, const [
        GenerationStatus.queued,
        GenerationStatus.processing,
        GenerationStatus.ready,
      ]);

      sub.cancel();
      repo.dispose();
      profiles.dispose();
    });
  });

  test('failure path ends in failed and refunds the spent credit', () {
    fakeAsync((async) {
      final profiles = MockProfileRepository();
      final repo = MockGenerationRepository(profiles, failWhen: (_, __) => true);

      repo.startGeneration(prompt: 'sunset drive', mood: Mood.energetic);
      async.flushMicrotasks();
      expect(profiles.current.credits, Profile.startingCredits - 1);

      async.elapse(_toProcessing + _toTerminal);

      final g = repo.current.single;
      expect(g.status, GenerationStatus.failed);
      expect(g.error, isNotNull);
      expect(g.trackUrl, isNull);

      // Credit refunded, no creation counted.
      expect(profiles.current.credits, Profile.startingCredits);
      expect(profiles.current.totalCreations, 0);

      repo.dispose();
      profiles.dispose();
    });
  });

  group('toggleFavorite (K14.1)', () {
    test('flips the flag and re-emits, idempotently round-trips', () {
      fakeAsync((async) {
        final profiles = MockProfileRepository();
        final repo = MockGenerationRepository(profiles)..seedDemo();
        addTearDown(repo.dispose);
        addTearDown(profiles.dispose);

        final emitted = <bool>[];
        final sub = repo
            .watchAll()
            .listen((items) => emitted.add(items.single.favorite));
        async.flushMicrotasks();

        expect(repo.current.single.favorite, isFalse);

        repo.toggleFavorite('seed-1');
        async.flushMicrotasks();
        expect(repo.current.single.favorite, isTrue);

        repo.toggleFavorite('seed-1');
        async.flushMicrotasks();
        expect(repo.current.single.favorite, isFalse);

        // initial(false) + on(true) + off(false)
        expect(emitted, const [false, true, false]);

        sub.cancel();
      });
    });

    test('returns the new state and no-ops on an unknown id', () async {
      final profiles = MockProfileRepository();
      final repo = MockGenerationRepository(profiles)..seedDemo();
      addTearDown(repo.dispose);
      addTearDown(profiles.dispose);

      expect(await repo.toggleFavorite('seed-1'), isTrue);
      expect(await repo.toggleFavorite('does-not-exist'), isFalse);
      expect(repo.current.single.favorite, isTrue);
    });
  });

  group('shareGeneration (K14.2)', () {
    test('returns a public link for a ready track', () async {
      final profiles = MockProfileRepository();
      final repo = MockGenerationRepository(profiles)..seedDemo();
      addTearDown(repo.dispose);
      addTearDown(profiles.dispose);

      final url = await repo.shareGeneration('seed-1');
      expect(url, 'https://vibecraft.app/s/seed-1');
    });

    test('rejects an unknown or not-ready generation', () async {
      final profiles = MockProfileRepository();
      final repo = MockGenerationRepository(profiles);
      addTearDown(repo.dispose); // cancels the queued job's pending timers
      addTearDown(profiles.dispose);

      // Unknown id.
      await expectLater(repo.shareGeneration('nope'), throwsStateError);

      // A freshly-started job is queued, not ready.
      await repo.startGeneration(prompt: 'sunset drive', mood: Mood.energetic);
      expect(repo.current.single.status, GenerationStatus.queued);
      await expectLater(
        repo.shareGeneration(repo.current.single.id),
        throwsStateError,
      );
    });
  });

  test('the default failure rule is deterministic for a given input', () {
    GenerationStatus runOnce() {
      late GenerationStatus terminal;
      fakeAsync((async) {
        final profiles = MockProfileRepository();
        final repo = MockGenerationRepository(profiles); // default rule
        repo.startGeneration(prompt: 'echoes in the rain', mood: Mood.lofi);
        async.elapse(_toProcessing + _toTerminal);
        terminal = repo.current.single.status;
        repo.dispose();
        profiles.dispose();
      });
      return terminal;
    }

    final first = runOnce();
    final second = runOnce();
    expect(first, second);
    expect(
      first,
      anyOf(GenerationStatus.ready, GenerationStatus.failed),
    );
  });
}
