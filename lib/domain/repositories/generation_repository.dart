import '../entities/generation.dart';
import '../entities/mood.dart';

/// Thrown when generation can't start. The UI maps [reason] to a localized
/// message; the codes mirror MASTER_PLAN's server validation.
class GenerationException implements Exception {
  const GenerationException(this.reason);
  final GenerationFailure reason;
}

enum GenerationFailure { invalidPrompt, noCredits }

/// Start and observe generations for the current user.
///
/// In the mock this runs a deterministic in-memory pipeline; in production the
/// same calls hit a `startGeneration` Cloud Function + a Firestore stream.
abstract interface class GenerationRepository {
  /// All of the user's generations, newest first, updated live as statuses
  /// advance (queued → processing → ready/failed).
  Stream<List<Generation>> watchAll();

  /// Current snapshot of [watchAll].
  List<Generation> get current;

  /// Validate, spend a credit, and enqueue a new generation.
  ///
  /// Throws [GenerationException] on invalid prompt or no credits.
  Future<Generation> startGeneration({
    required String prompt,
    required Mood mood,
  });

  /// Toggle the favorite flag on the generation with [id] (K14.1). Routes
  /// through the `toggleFavorite` callable on Firebase (writes are server-side);
  /// the new state flows back through [watchAll]. Returns the resulting flag.
  Future<bool> toggleFavorite(String id);

  /// Publish a ready generation as a public link (K14.2). Routes through the
  /// `shareGeneration` callable; returns the shareable URL. Throws if the track
  /// isn't ready, the caller isn't the owner, or the share otherwise fails.
  Future<String> shareGeneration(String id);
}
