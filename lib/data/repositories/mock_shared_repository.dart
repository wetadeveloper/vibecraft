import '../../domain/entities/shared_track.dart';
import '../../domain/repositories/generation_repository.dart';

import '../../domain/repositories/shared_repository.dart';

/// In-memory [SharedRepository] for the demo backend (K14.3).
///
/// [MockGenerationRepository.shareGeneration] mints a link of the form
/// `…/s/{generationId}`, so a share id here is just a generation id — this
/// resolves it back to a [SharedTrack] from the live generation list.
class MockSharedRepository implements SharedRepository {
  MockSharedRepository(this._generations);

  final GenerationRepository _generations;

  @override
  Future<SharedTrack?> fetch(String shareId) async {
    for (final g in _generations.current) {
      if (g.id == shareId && g.isReady) {
        return SharedTrack(
          id: g.id,
          mood: g.mood,
          coverSeed: g.coverSeed,
          title: g.title,
          prompt: g.prompt,
          trackUrl: g.trackUrl,
          durationSec: g.durationSec,
        );
      }
    }
    return null;
  }
}
