import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/injection_container.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/routes/app_router.dart';
import '../../domain/entities/shared_track.dart';
import '../../domain/repositories/shared_repository.dart';
import '../common/mood_x.dart';
import '../common/widgets/procedural_cover.dart';
import '../player/player_cubit.dart';

/// Public viewer for a shared track (K14.3), reached via `/s/:id`.
///
/// No account required: reads the world-readable `shared/{id}` doc and lets a
/// third party listen, then nudges them to open the app and make their own.
class SharedTrackScreen extends StatefulWidget {
  const SharedTrackScreen({super.key, required this.shareId});
  final String shareId;

  @override
  State<SharedTrackScreen> createState() => _SharedTrackScreenState();
}

class _SharedTrackScreenState extends State<SharedTrackScreen> {
  late final Future<SharedTrack?> _future =
      sl<SharedRepository>().fetch(widget.shareId);

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    return Scaffold(
      backgroundColor: v.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(context.l10n.sharedBadge),
      ),
      body: FutureBuilder<SharedTrack?>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: v.primary));
          }
          final track = snap.data;
          if (track == null) return const _NotFound();
          return _SharedView(track: track);
        },
      ),
    );
  }
}

class _SharedView extends StatelessWidget {
  const _SharedView({required this.track});
  final SharedTrack track;

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    final l10n = context.l10n;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: AspectRatio(
                aspectRatio: 1,
                child: ProceduralCover(seed: track.coverSeed, radius: 0),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              track.title ?? track.prompt ?? l10n.sharedBadge,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              track.mood.label(l10n),
              textAlign: TextAlign.center,
              style: context.textTheme.bodyMedium?.copyWith(color: v.textMuted),
            ),
            const SizedBox(height: 24),
            _PlayButton(track: track),
            const Spacer(),
            _MakeYoursCta(),
          ],
        ),
      ),
    );
  }
}

class _PlayButton extends StatelessWidget {
  const _PlayButton({required this.track});
  final SharedTrack track;

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    final playable = track.toGeneration();
    return BlocBuilder<PlayerCubit, PlayerState>(
      buildWhen: (a, b) =>
          a.track?.id == playable.id || b.track?.id == playable.id,
      builder: (context, state) {
        final isCurrent = state.track?.id == playable.id;
        final isPlaying = isCurrent && state.isPlaying;
        return FilledButton.icon(
          onPressed: () => context.read<PlayerCubit>().play(playable),
          style: FilledButton.styleFrom(
            backgroundColor: v.primary,
            foregroundColor: v.onPrimary,
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          icon: Icon(isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
          label: Text(track.durationLabel),
        );
      },
    );
  }
}

extension on SharedTrack {
  /// `m:ss`, or `--:--` while unknown — mirrors [Generation.durationLabel].
  String get durationLabel {
    final s = durationSec;
    if (s == null) return '--:--';
    return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }
}

class _MakeYoursCta extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    final l10n = context.l10n;
    return Column(
      children: [
        Text(
          l10n.sharedCtaTitle,
          style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => context.go(AppRoutes.home),
          style: OutlinedButton.styleFrom(
            foregroundColor: v.primary,
            side: BorderSide(color: v.primary),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
          child: Text(l10n.sharedCtaButton),
        ),
      ],
    );
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound();

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    final l10n = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.link_off_rounded, size: 44, color: v.textMuted),
            const SizedBox(height: 16),
            Text(
              l10n.sharedNotFoundTitle,
              style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.sharedNotFoundBody,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyMedium?.copyWith(color: v.textMuted),
            ),
            const SizedBox(height: 20),
            OutlinedButton(
              onPressed: () => context.go(AppRoutes.home),
              child: Text(l10n.sharedCtaButton),
            ),
          ],
        ),
      ),
    );
  }
}
