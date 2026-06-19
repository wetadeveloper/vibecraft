import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vibecraft/data/repositories/mock_generation_repository.dart';
import 'package:vibecraft/data/repositories/mock_profile_repository.dart';
import 'package:vibecraft/domain/entities/mood.dart';
import 'package:vibecraft/domain/entities/profile.dart';
import 'package:vibecraft/presentation/studio/studio_cubit.dart';

const _pipeline = Duration(milliseconds: 3200);

void main() {
  group('StudioCubit feedback', () {
    test('reports invalidPrompt and spends nothing', () async {
      final profiles = MockProfileRepository();
      final repo = MockGenerationRepository(profiles);
      final cubit = StudioCubit(repo, profiles);
      addTearDown(() async {
        await cubit.close();
        repo.dispose();
        profiles.dispose();
      });

      await cubit.generate(prompt: 'ab', mood: Mood.chill);

      expect(cubit.state.feedback, StudioFeedback.invalidPrompt);
      expect(cubit.state.profile.credits, Profile.startingCredits);
      expect(cubit.state.isEmpty, isTrue);
    });

    test('reports noCredits when the balance is empty', () async {
      final profiles = MockProfileRepository(credits: 0);
      final repo = MockGenerationRepository(profiles);
      final cubit = StudioCubit(repo, profiles);
      addTearDown(() async {
        await cubit.close();
        repo.dispose();
        profiles.dispose();
      });

      await cubit.generate(prompt: 'a proper prompt', mood: Mood.chill);

      expect(cubit.state.feedback, StudioFeedback.noCredits);
      expect(cubit.state.hasCredits, isFalse);
    });

    test('clearFeedback wipes the transient feedback', () async {
      final profiles = MockProfileRepository();
      final repo = MockGenerationRepository(profiles);
      final cubit = StudioCubit(repo, profiles);
      addTearDown(() async {
        await cubit.close();
        repo.dispose();
        profiles.dispose();
      });

      await cubit.generate(prompt: 'ab', mood: Mood.chill);
      expect(cubit.state.feedback, isNotNull);

      cubit.clearFeedback();
      expect(cubit.state.feedback, isNull);
    });
  });

  test('renameProfile folds the new name into state', () async {
    final profiles = MockProfileRepository();
    final repo = MockGenerationRepository(profiles);
    final cubit = StudioCubit(repo, profiles);
    addTearDown(() async {
      await cubit.close();
      repo.dispose();
      profiles.dispose();
    });

    await cubit.renameProfile('Furkan');
    await Future<void>.delayed(Duration.zero);

    expect(cubit.state.profile.displayName, 'Furkan');
  });

  test('folds the live pipeline into ready tracks', () {
    fakeAsync((async) {
      final profiles = MockProfileRepository();
      final repo = MockGenerationRepository(profiles, failWhen: (_, __) => false);
      final cubit = StudioCubit(repo, profiles);
      async.flushMicrotasks(); // activate the repository stream subscriptions

      cubit.generate(prompt: 'sunset drive', mood: Mood.energetic);
      async.flushMicrotasks();

      expect(cubit.state.feedback, StudioFeedback.started);
      expect(cubit.state.isGenerating, isTrue);
      expect(cubit.state.profile.credits, Profile.startingCredits - 1);

      async.elapse(_pipeline);

      expect(cubit.state.isGenerating, isFalse);
      expect(cubit.state.readyTracks, hasLength(1));
      expect(cubit.state.profile.totalCreations, 1);

      cubit.close();
      repo.dispose();
      profiles.dispose();
    });
  });

  test('generationById resolves a push tap to the live ready track', () {
    fakeAsync((async) {
      final profiles = MockProfileRepository();
      final repo = MockGenerationRepository(profiles, failWhen: (_, __) => false);
      final cubit = StudioCubit(repo, profiles);
      async.flushMicrotasks();

      cubit.generate(prompt: 'sunset drive', mood: Mood.energetic);
      async.elapse(_pipeline);

      final ready = cubit.state.readyTracks.single;
      expect(cubit.generationById(ready.id), ready);
      expect(cubit.generationById('missing-id'), isNull);

      cubit.close();
      repo.dispose();
      profiles.dispose();
    });
  });

  test('a failed generation refunds the credit in the folded state', () {
    fakeAsync((async) {
      final profiles = MockProfileRepository();
      final repo = MockGenerationRepository(profiles, failWhen: (_, __) => true);
      final cubit = StudioCubit(repo, profiles);
      async.flushMicrotasks();

      cubit.generate(prompt: 'sunset drive', mood: Mood.energetic);
      async.elapse(_pipeline);

      expect(cubit.state.readyTracks, isEmpty);
      expect(cubit.state.isGenerating, isFalse);
      expect(cubit.state.generations.single.isFailed, isTrue);
      expect(cubit.state.profile.credits, Profile.startingCredits);
      expect(cubit.state.profile.totalCreations, 0);

      cubit.close();
      repo.dispose();
      profiles.dispose();
    });
  });
}
