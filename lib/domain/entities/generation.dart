import 'package:equatable/equatable.dart';

import 'mood.dart';

/// Lifecycle of a generation, mirroring MASTER_PLAN §1.2 state machine.
enum GenerationStatus { queued, processing, ready, failed }

/// A single "vibe → track" job. Immutable; the data layer emits new instances
/// as the status advances (queued → processing → ready/failed).
class Generation extends Equatable {
  const Generation({
    required this.id,
    required this.prompt,
    required this.mood,
    required this.status,
    required this.coverSeed,
    required this.createdAt,
    this.title,
    this.trackUrl,
    this.durationSec,
    this.error,
    this.favorite = false,
  });

  final String id;
  final String prompt;
  final Mood mood;
  final GenerationStatus status;

  /// Deterministic seed for the procedural cover (see [CoverSeed]).
  final String coverSeed;
  final DateTime createdAt;

  /// Editorial track title assigned when [status] becomes ready.
  final String? title;
  final String? trackUrl;
  final int? durationSec;
  final String? error;

  /// User-marked favorite (K14.1). Toggled server-side via `toggleFavorite`.
  final bool favorite;

  bool get isReady => status == GenerationStatus.ready;
  bool get isProcessing =>
      status == GenerationStatus.queued || status == GenerationStatus.processing;
  bool get isFailed => status == GenerationStatus.failed;

  /// `m:ss` formatted duration, or `--:--` while unknown.
  String get durationLabel {
    final s = durationSec;
    if (s == null) return '--:--';
    final m = s ~/ 60;
    final sec = (s % 60).toString().padLeft(2, '0');
    return '$m:$sec';
  }

  Generation copyWith({
    GenerationStatus? status,
    String? title,
    String? trackUrl,
    int? durationSec,
    String? error,
    bool? favorite,
  }) {
    return Generation(
      id: id,
      prompt: prompt,
      mood: mood,
      coverSeed: coverSeed,
      createdAt: createdAt,
      status: status ?? this.status,
      title: title ?? this.title,
      trackUrl: trackUrl ?? this.trackUrl,
      durationSec: durationSec ?? this.durationSec,
      error: error ?? this.error,
      favorite: favorite ?? this.favorite,
    );
  }

  @override
  List<Object?> get props => [
    id,
    prompt,
    mood,
    status,
    coverSeed,
    createdAt,
    title,
    trackUrl,
    durationSec,
    error,
    favorite,
  ];
}
