import '../../domain/entities/challenge.dart';
import '../../domain/entities/mood.dart';
import '../../domain/repositories/challenge_repository.dart';

/// In-memory [ChallengeRepository] for the demo backend (K15.2).
///
/// Mirrors the `dailyChallenge` function's deterministic, day-rotated selection
/// so the Home card behaves like production: a stable pick per UTC day that
/// changes the next day.
class MockChallengeRepository implements ChallengeRepository {
  const MockChallengeRepository();

  static const _pool = <Challenge>[
    Challenge(
      date: '',
      theme: 'rainy-window',
      mood: Mood.lofi,
      titleByLocale: {'tr': 'Yağmurlu Pencere', 'en': 'Rainy Window'},
      promptByLocale: {
        'tr': 'camda yağmur damlaları, sıcak bir kahve ve eski bir plak',
        'en': 'raindrops on the glass, warm coffee and an old vinyl record',
      },
    ),
    Challenge(
      date: '',
      theme: 'midnight-drive',
      mood: Mood.energetic,
      titleByLocale: {'tr': 'Gece Yarısı Sürüşü', 'en': 'Midnight Drive'},
      promptByLocale: {
        'tr': 'boş otobanda neon ışıkları, hızlanan bir gece sürüşü',
        'en': 'neon lights on an empty highway, an accelerating night drive',
      },
    ),
    Challenge(
      date: '',
      theme: 'first-light',
      mood: Mood.chill,
      titleByLocale: {'tr': 'İlk Işık', 'en': 'First Light'},
      promptByLocale: {
        'tr': 'şafak sökerken sahilde yavaşça uyanan bir sabah',
        'en': 'a morning slowly waking on the shore as dawn breaks',
      },
    ),
  ];

  @override
  Future<Challenge?> today() async {
    final now = DateTime.now().toUtc();
    final date = now.toIso8601String().substring(0, 10);
    final dayIndex = now.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
    final pick = _pool[dayIndex % _pool.length];
    return Challenge(
      date: date,
      theme: pick.theme,
      mood: pick.mood,
      titleByLocale: pick.titleByLocale,
      promptByLocale: pick.promptByLocale,
    );
  }
}
