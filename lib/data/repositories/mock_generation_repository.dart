import 'dart:async';

import '../../domain/entities/generation.dart';
import '../../domain/entities/mood.dart';
import '../../domain/repositories/generation_repository.dart';
import '../../domain/services/cover_seed.dart';
import '../../domain/services/prompt_validator.dart';
import 'mock_profile_repository.dart';

/// In-memory generation pipeline that simulates the server (MASTER_PLAN §1.2).
///
/// `startGeneration` spends a credit and enqueues a job; a [Timer] then walks it
/// queued → processing → ready (or failed + refund). Swapping this for the real
/// `startGeneration` Cloud Function + Firestore stream is a drop-in change.
class MockGenerationRepository implements GenerationRepository {
  MockGenerationRepository(
    this._profiles, {
    bool Function(String prompt, Mood mood)? failWhen,
  }) : _failWhen = failWhen ?? _defaultFailure;

  final MockProfileRepository _profiles;

  /// Deterministic "did the server fail this job?" rule, evaluated when a job
  /// settles (MASTER_PLAN §1.2 `processing → failed (+ refund)`). Injectable so
  /// tests can force either branch; the default fails roughly one in five jobs.
  final bool Function(String prompt, Mood mood) _failWhen;

  static bool _defaultFailure(String prompt, Mood mood) =>
      CoverSeed.from(prompt, mood).value.hashCode.abs() % 5 == 0;

  final List<Generation> _items = [];
  final _controller = StreamController<List<Generation>>.broadcast();
  final _timers = <Timer>[];

  // Deterministic, pre-localized track titles per mood.
  static const _titles = <Mood, List<String>>{
    Mood.chill: ['İlk Işık', 'Sahil Esintisi', 'Pus'],
    Mood.energetic: ['Gece Sürüşü', 'Neon Kalp', 'Kıvılcım'],
    Mood.lofi: ['Yağmur Sonrası', 'Geç Saat', 'Kaset'],
    Mood.epic: ['Zafer', 'Yükseliş', 'Son Perde'],
    Mood.romantic: ['Yakın', 'Mektup', 'Akşam Vakti'],
  };

  static const _durations = [118, 134, 142, 151, 167];

  /// Real, streamable demo audio (royalty-free). No backend yet, so a ready
  /// track points at one of these so playback actually plays sound. Swapping in
  /// the real generated `trackUrl` later is a one-line change in [_settle].
  static const _demoTracks = [
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3',
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-5.mp3',
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-8.mp3',
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-9.mp3',
  ];

  /// Seed the demo with one finished track so Home opens in the rich state.
  void seedDemo() {
    final cover = CoverSeed.from('gece sürüşü için enerjik', Mood.energetic);
    _items.add(
      Generation(
        id: 'seed-1',
        prompt: 'gece sürüşü için enerjik bir parça',
        mood: Mood.energetic,
        status: GenerationStatus.ready,
        coverSeed: cover.value,
        createdAt: DateTime.now().subtract(const Duration(minutes: 8)),
        title: 'Gece Sürüşü',
        trackUrl: _demoTracks[1],
        durationSec: 118,
      ),
    );
  }

  @override
  List<Generation> get current => List.unmodifiable(_items);

  @override
  Stream<List<Generation>> watchAll() async* {
    yield current;
    yield* _controller.stream;
  }

  @override
  Future<Generation> startGeneration({
    required String prompt,
    required Mood mood,
  }) async {
    if (!PromptValidator.isValid(prompt)) {
      throw const GenerationException(GenerationFailure.invalidPrompt);
    }
    if (!_profiles.spendCredit()) {
      throw const GenerationException(GenerationFailure.noCredits);
    }

    final id = 'gen-${DateTime.now().microsecondsSinceEpoch}';
    final cover = CoverSeed.from(prompt, mood);
    final job = Generation(
      id: id,
      prompt: prompt.trim(),
      mood: mood,
      status: GenerationStatus.queued,
      coverSeed: cover.value,
      createdAt: DateTime.now(),
    );
    _items.insert(0, job);
    _emit();

    _schedule(const Duration(milliseconds: 600), () => _advance(id, _toProcessing));
    _schedule(const Duration(milliseconds: 3200), () => _settle(id, cover));
    return job;
  }

  @override
  Future<bool> toggleFavorite(String id) async {
    final i = _items.indexWhere((g) => g.id == id);
    if (i == -1) return false;
    final next = !_items[i].favorite;
    _items[i] = _items[i].copyWith(favorite: next);
    _emit();
    return next;
  }

  @override
  Future<String> shareGeneration(String id) async {
    final i = _items.indexWhere((g) => g.id == id);
    if (i == -1 || !_items[i].isReady) {
      throw StateError('not-shareable');
    }
    // Mirrors the server's link shape (shareGeneration). No real public doc in
    // the in-memory backend; the URL is deterministic from the generation id.
    return 'https://vibecraft.app/s/$id';
  }

  Generation _toProcessing(Generation g) =>
      g.copyWith(status: GenerationStatus.processing);

  void _advance(String id, Generation Function(Generation) f) {
    final i = _items.indexWhere((g) => g.id == id);
    if (i == -1) return;
    _items[i] = f(_items[i]);
    _emit();
  }

  /// Final transition (§1.2): either `ready` (track assigned, creation counted)
  /// or `failed` with the spent credit refunded.
  void _settle(String id, CoverSeed cover) {
    final i = _items.indexWhere((g) => g.id == id);
    if (i == -1) return;
    final g = _items[i];

    if (_failWhen(g.prompt, g.mood)) {
      _items[i] = g.copyWith(
        status: GenerationStatus.failed,
        error: 'generation_failed',
      );
      _profiles.refundCredit();
      _emit();
      return;
    }

    // Deterministic title/duration/track selection from the seed hash.
    final pool = _titles[g.mood]!;
    final h = cover.value.hashCode.abs();
    _items[i] = g.copyWith(
      status: GenerationStatus.ready,
      title: pool[h % pool.length],
      durationSec: _durations[h % _durations.length],
      trackUrl: _demoTracks[h % _demoTracks.length],
    );
    _profiles.markCreationSucceeded();
    _emit();
  }

  void _schedule(Duration d, void Function() action) {
    _timers.add(Timer(d, action));
  }

  void _emit() => _controller.add(current);

  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    _controller.close();
  }
}
