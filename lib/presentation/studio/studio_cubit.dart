import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/generation.dart';
import '../../domain/entities/mood.dart';
import '../../domain/entities/profile.dart';
import '../../domain/entities/promo_reward.dart';
import '../../domain/repositories/generation_repository.dart';
import '../../domain/repositories/profile_repository.dart';

part 'studio_state.dart';

/// App-wide hub for the profile + generations, shared by Home and Library.
///
/// Holds the live state and exposes [generate]. The mock pipeline pushes status
/// updates through the repository streams, which this cubit folds into state.
class StudioCubit extends Cubit<StudioState> {
  StudioCubit(this._generations, this._profiles)
    : super(
        StudioState(
          profile: _profiles.current,
          generations: _generations.current,
        ),
      ) {
    _genSub = _generations.watchAll().listen(
      (items) => emit(state.copyWith(generations: items)),
    );
    _profileSub = _profiles.watch().listen(
      (profile) => emit(state.copyWith(profile: profile)),
    );
  }

  final GenerationRepository _generations;
  final ProfileRepository _profiles;
  late final StreamSubscription<List<Generation>> _genSub;
  late final StreamSubscription<Profile> _profileSub;

  Future<void> generate({required String prompt, required Mood mood}) async {
    try {
      await _generations.startGeneration(prompt: prompt, mood: mood);
      emit(state.copyWith(feedback: StudioFeedback.started));
    } on GenerationException catch (e) {
      emit(
        state.copyWith(
          feedback: switch (e.reason) {
            GenerationFailure.invalidPrompt => StudioFeedback.invalidPrompt,
            GenerationFailure.noCredits => StudioFeedback.noCredits,
          },
        ),
      );
    }
  }

  /// The generation with [id] from the live list, or null if not loaded yet.
  /// Used to resolve a push tap (carries only the id) to a playable track.
  Generation? generationById(String id) {
    for (final g in state.generations) {
      if (g.id == id) return g;
    }
    return null;
  }

  /// Rename the profile. The repository write flows back through the profile
  /// stream, which folds the new name into [state].
  Future<void> renameProfile(String name) =>
      _profiles.updateDisplayName(name);

  /// Mock paywall upgrades (T3). Both flow back through the profile stream.
  Future<void> goPro() => _profiles.goPro();
  Future<void> addCredits(int count) => _profiles.addCredits(count);

  /// Redeem a promo code (K12.3). The grant flows back through the profile
  /// stream; returns the [PromoReward] (or throws [PromoException]) so the UI
  /// can confirm precisely what was granted.
  Future<PromoReward> redeemPromoCode(String code) =>
      _profiles.redeemPromoCode(code);

  /// Toggle the favorite flag on a generation (K14.1). The new state flows back
  /// through the generations stream, which folds it into [state]. Failures are
  /// swallowed: the heart simply stays put.
  Future<void> toggleFavorite(String id) async {
    try {
      await _generations.toggleFavorite(id);
    } catch (_) {
      // Server rejected (offline / not owner) — the live snapshot is unchanged.
    }
  }

  /// Publish a ready generation and return its public link (K14.2), or null if
  /// the share failed so the UI can show an error.
  Future<String?> shareGeneration(String id) async {
    try {
      final url = await _generations.shareGeneration(id);
      return url.isEmpty ? null : url;
    } catch (_) {
      return null;
    }
  }

  void clearFeedback() => emit(state.copyWith(clearFeedback: true));

  @override
  Future<void> close() {
    _genSub.cancel();
    _profileSub.cancel();
    return super.close();
  }
}
