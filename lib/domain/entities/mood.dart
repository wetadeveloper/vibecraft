/// The vibe/genre a user can attach to a generation.
///
/// Pure domain — UI maps each value to a localized label and a cover palette;
/// the enum itself carries only a stable [id] used for persistence and the
/// deterministic mock track pool.
enum Mood {
  chill('chill'),
  energetic('energetic'),
  lofi('lofi'),
  epic('epic'),
  romantic('romantic');

  const Mood(this.id);

  /// Stable identifier persisted to the data layer (never localized).
  final String id;

  static Mood fromId(String id) =>
      Mood.values.firstWhere((m) => m.id == id, orElse: () => Mood.chill);
}
