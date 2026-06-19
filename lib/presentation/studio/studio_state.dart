part of 'studio_cubit.dart';

/// Transient one-shot feedback for the UI (snackbars). Cleared after shown.
enum StudioFeedback { started, invalidPrompt, noCredits }

class StudioState extends Equatable {
  const StudioState({
    required this.profile,
    required this.generations,
    this.feedback,
  });

  final Profile profile;
  final List<Generation> generations;
  final StudioFeedback? feedback;

  bool get isEmpty => generations.isEmpty;
  bool get hasCredits => profile.hasCredits;
  bool get isGenerating => generations.any((g) => g.isProcessing);

  /// Ready tracks only, newest first — used by Library.
  List<Generation> get readyTracks =>
      generations.where((g) => g.isReady).toList(growable: false);

  StudioState copyWith({
    Profile? profile,
    List<Generation>? generations,
    StudioFeedback? feedback,
    bool clearFeedback = false,
  }) {
    return StudioState(
      profile: profile ?? this.profile,
      generations: generations ?? this.generations,
      feedback: clearFeedback ? null : (feedback ?? this.feedback),
    );
  }

  @override
  List<Object?> get props => [profile, generations, feedback];
}
