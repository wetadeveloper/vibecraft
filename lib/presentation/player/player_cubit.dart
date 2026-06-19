import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';

import '../../core/utils/app_logger.dart';
import '../../domain/entities/generation.dart';

/// Mini-player state. There is no generation backend yet, so a ready track
/// points at a real, streamable demo URL ([Generation.trackUrl]) and [just_audio]
/// plays actual sound. [position]/[duration] come straight from the audio engine.
class PlayerState extends Equatable {
  const PlayerState({
    this.track,
    this.isPlaying = false,
    this.position = 0,
    this.durationOverride,
    this.buffering = false,
  });

  /// Currently loaded track, or null when nothing is playing.
  final Generation? track;
  final bool isPlaying;

  /// Elapsed seconds (from the audio engine).
  final int position;

  /// Real audio duration in seconds, once known. Falls back to the track's
  /// metadata while the file is still loading.
  final int? durationOverride;

  /// True while the audio source is loading / buffering.
  final bool buffering;

  int get duration => durationOverride ?? track?.durationSec ?? 0;
  double get progress => duration == 0 ? 0 : (position / duration).clamp(0, 1);

  String _fmt(int s) => '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  String get positionLabel => _fmt(position);
  String get durationLabel => _fmt(duration);

  PlayerState copyWith({
    Generation? track,
    bool? isPlaying,
    int? position,
    int? durationOverride,
    bool? buffering,
    bool clearTrack = false,
  }) {
    return PlayerState(
      track: clearTrack ? null : (track ?? this.track),
      isPlaying: isPlaying ?? this.isPlaying,
      position: position ?? this.position,
      durationOverride: durationOverride ?? this.durationOverride,
      buffering: buffering ?? this.buffering,
    );
  }

  @override
  List<Object?> get props => [track, isPlaying, position, durationOverride, buffering];
}

class PlayerCubit extends Cubit<PlayerState> {
  PlayerCubit() : super(const PlayerState()) {
    _wireStreams();
  }

  final AudioPlayer _player = AudioPlayer();
  final List<StreamSubscription<dynamic>> _subs = [];

  void _wireStreams() {
    // Engine position → elapsed seconds.
    _subs.add(_player.positionStream.listen((pos) {
      if (state.track == null) return;
      emit(state.copyWith(position: pos.inSeconds));
    }));
    // Real duration, once the header is parsed.
    _subs.add(_player.durationStream.listen((d) {
      if (d == null || state.track == null) return;
      emit(state.copyWith(durationOverride: d.inSeconds));
    }));
    // Play/pause + buffering + end-of-track.
    _subs.add(_player.playerStateStream.listen((ps) {
      if (state.track == null) return;
      if (ps.processingState == ProcessingState.completed) {
        _player.pause();
        _player.seek(Duration.zero);
        emit(state.copyWith(isPlaying: false, position: 0));
      } else {
        final buffering = ps.processingState == ProcessingState.loading ||
            ps.processingState == ProcessingState.buffering;
        emit(state.copyWith(isPlaying: ps.playing, buffering: buffering));
      }
    }));
  }

  /// Load + play a track. Tapping the same track toggles play/pause.
  Future<void> play(Generation track) async {
    if (state.track?.id == track.id) {
      toggle();
      return;
    }

    emit(PlayerState(track: track, isPlaying: true, position: 0, buffering: true));

    final url = track.trackUrl;
    if (url == null || !url.startsWith('http')) {
      // No real source (shouldn't happen with the demo data) — bail gracefully.
      AppLogger.warning('PlayerCubit', 'Track ${track.id} has no playable URL');
      emit(state.copyWith(isPlaying: false, buffering: false));
      return;
    }

    try {
      await _player.setUrl(url);
      await _player.play();
    } catch (e, st) {
      AppLogger.error('PlayerCubit', 'Failed to play ${track.id}', e, st);
      emit(state.copyWith(isPlaying: false, buffering: false));
    }
  }

  void toggle() {
    if (state.track == null) return;
    if (state.isPlaying) {
      _player.pause();
    } else {
      _player.play();
    }
  }

  @override
  Future<void> close() {
    for (final s in _subs) {
      s.cancel();
    }
    _player.dispose();
    return super.close();
  }
}
