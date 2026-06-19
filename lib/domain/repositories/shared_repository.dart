import '../entities/shared_track.dart';

/// Read a publicly-shared track by its share id (K14.3).
///
/// `shared/{shareId}` is world-readable (see `firestore.rules`), so this needs
/// no auth — a third party can open a `/s/:id` link without an account.
abstract interface class SharedRepository {
  /// Fetch the shared track, or null if the id doesn't exist.
  Future<SharedTrack?> fetch(String shareId);
}
