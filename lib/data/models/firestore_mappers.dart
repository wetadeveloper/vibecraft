import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/challenge.dart';
import '../../domain/entities/generation.dart';
import '../../domain/entities/mood.dart';
import '../../domain/entities/profile.dart';
import '../../domain/entities/shared_track.dart';

/// Firestore ⇄ domain mapping for `profiles/{uid}` and `generations/{id}`.
///
/// Keeps the SDK types out of the domain layer; the repositories use these to
/// translate snapshots into the same entities the mock layer emits.

extension ProfileMapper on DocumentSnapshot<Map<String, dynamic>> {
  Profile toProfile() {
    final data = this.data() ?? const {};
    return Profile(
      displayName: (data['displayName'] as String?) ?? 'Misafir',
      credits: (data['credits'] as num?)?.toInt() ?? Profile.startingCredits,
      totalCreations: (data['totalCreations'] as num?)?.toInt() ?? 0,
      isPro: (data['isPro'] as bool?) ?? false,
      proExpiresAt: (data['proExpiresAt'] as Timestamp?)?.toDate(),
    );
  }
}

extension GenerationMapper on QueryDocumentSnapshot<Map<String, dynamic>> {
  Generation toGeneration() {
    final data = this.data();
    return Generation(
      id: id,
      prompt: (data['prompt'] as String?) ?? '',
      mood: Mood.fromId((data['mood'] as String?) ?? Mood.chill.id),
      status: _statusFrom(data['status'] as String?),
      coverSeed: (data['coverSeed'] as String?) ?? '',
      // serverTimestamp is null on the local echo before the write lands.
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      title: data['title'] as String?,
      trackUrl: data['trackUrl'] as String?,
      durationSec: (data['durationSec'] as num?)?.toInt(),
      error: data['error'] as String?,
      favorite: (data['favorite'] as bool?) ?? false,
    );
  }
}

extension SharedTrackMapper on DocumentSnapshot<Map<String, dynamic>> {
  /// `shared/{shareId}` → [SharedTrack]. Returns null on a missing doc so the
  /// public viewer can show a "not found" state. (K14.3)
  SharedTrack? toSharedTrack() {
    if (!exists) return null;
    final data = this.data() ?? const {};
    return SharedTrack(
      id: id,
      mood: Mood.fromId((data['mood'] as String?) ?? Mood.chill.id),
      coverSeed: (data['coverSeed'] as String?) ?? '',
      title: data['title'] as String?,
      prompt: data['prompt'] as String?,
      trackUrl: data['trackUrl'] as String?,
      durationSec: (data['durationSec'] as num?)?.toInt(),
    );
  }
}

extension ChallengeMapper on DocumentSnapshot<Map<String, dynamic>> {
  /// `challenges/{date}` → [Challenge]. Returns null on a missing doc so the
  /// Home card hides when no challenge is published yet. (K15.2)
  Challenge? toChallenge() {
    if (!exists) return null;
    final data = this.data() ?? const {};
    return Challenge(
      date: (data['date'] as String?) ?? id,
      theme: (data['theme'] as String?) ?? '',
      mood: Mood.fromId((data['mood'] as String?) ?? Mood.chill.id),
      titleByLocale: _localeMap(data['title']),
      promptByLocale: _localeMap(data['prompt']),
    );
  }
}

/// Coerce a Firestore `{tr: …, en: …}` map into `Map<String, String>`, dropping
/// non-string values defensively.
Map<String, String> _localeMap(Object? raw) {
  if (raw is! Map) return const {};
  final out = <String, String>{};
  raw.forEach((k, v) {
    if (k is String && v is String) out[k] = v;
  });
  return out;
}

GenerationStatus _statusFrom(String? raw) {
  return switch (raw) {
    'processing' => GenerationStatus.processing,
    'ready' => GenerationStatus.ready,
    'failed' => GenerationStatus.failed,
    _ => GenerationStatus.queued,
  };
}
