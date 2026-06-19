import 'package:flutter_test/flutter_test.dart';
import 'package:vibecraft/data/repositories/mock_challenge_repository.dart';
import 'package:vibecraft/domain/entities/challenge.dart';
import 'package:vibecraft/domain/entities/mood.dart';

/// K15.2 — daily challenge entity + mock repository.
void main() {
  Challenge sample() => const Challenge(
        date: '2026-06-19',
        theme: 'rainy-window',
        mood: Mood.lofi,
        titleByLocale: {'tr': 'Yağmurlu Pencere', 'en': 'Rainy Window'},
        promptByLocale: {'tr': 'camda yağmur', 'en': 'rain on glass'},
      );

  group('Challenge locale resolution', () {
    test('returns the requested locale', () {
      expect(sample().title('tr'), 'Yağmurlu Pencere');
      expect(sample().prompt('en'), 'rain on glass');
    });

    test('falls back to English for an unknown locale', () {
      expect(sample().title('de'), 'Rainy Window');
      expect(sample().prompt('fr'), 'rain on glass');
    });

    test('empty map resolves to empty string, never throws', () {
      const c = Challenge(
        date: 'x',
        theme: 't',
        mood: Mood.chill,
        titleByLocale: {},
        promptByLocale: {},
      );
      expect(c.title('tr'), '');
    });
  });

  group('MockChallengeRepository', () {
    test('today() returns a challenge keyed to the current UTC day', () async {
      final c = await const MockChallengeRepository().today();
      final today = DateTime.now().toUtc().toIso8601String().substring(0, 10);
      expect(c, isNotNull);
      expect(c!.date, today);
      expect(c.titleByLocale, isNotEmpty);
    });

    test('selection is deterministic across calls on the same day', () async {
      const repo = MockChallengeRepository();
      final a = await repo.today();
      final b = await repo.today();
      expect(a!.theme, b!.theme);
    });
  });
}
