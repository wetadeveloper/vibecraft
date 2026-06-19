import '../entities/challenge.dart';

/// Read the daily challenge (K15.2).
///
/// `challenges/{date}` is written by the `dailyChallenge` schedule (admin SDK)
/// and is read-only to signed-in clients (see `firestore.rules`).
abstract interface class ChallengeRepository {
  /// Today's challenge (keyed by the UTC day), or null if none is published yet
  /// — the Home card simply hides in that case.
  Future<Challenge?> today();
}
