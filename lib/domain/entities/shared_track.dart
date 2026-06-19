import 'package:equatable/equatable.dart';

import 'generation.dart';
import 'mood.dart';

/// A publicly-shared track (K14.3), read from `shared/{shareId}` without auth.
///
/// Carries only what the public viewer needs — no owner-private fields. The
/// share link (`/s/:id`) resolves to one of these; [toGeneration] adapts it into
/// a playable [Generation] for the [PlayerCubit].
class SharedTrack extends Equatable {
  const SharedTrack({
    required this.id,
    required this.mood,
    required this.coverSeed,
    this.title,
    this.prompt,
    this.trackUrl,
    this.durationSec,
  });

  final String id;
  final Mood mood;
  final String coverSeed;
  final String? title;
  final String? prompt;
  final String? trackUrl;
  final int? durationSec;

  /// Adapts the shared doc into a ready [Generation] the player can load. The
  /// id is namespaced so it never collides with the viewer's own generations.
  Generation toGeneration() => Generation(
        id: 'shared-$id',
        prompt: prompt ?? '',
        mood: mood,
        status: GenerationStatus.ready,
        coverSeed: coverSeed,
        createdAt: DateTime.now(),
        title: title,
        trackUrl: trackUrl,
        durationSec: durationSec,
      );

  @override
  List<Object?> get props => [id, mood, coverSeed, title, prompt, trackUrl, durationSec];
}
