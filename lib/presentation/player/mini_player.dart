import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/extensions/context_extensions.dart';
import '../common/widgets/equalizer_bars.dart';
import '../common/widgets/procedural_cover.dart';
import 'player_cubit.dart';

/// Persistent mini player that sticks above the bottom nav while a track plays.
/// Sits inside the shell so it survives tab switches.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlayerCubit, PlayerState>(
      builder: (context, state) {
        final track = state.track;
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          transitionBuilder: (child, anim) => SizeTransition(
            sizeFactor: anim,
            axisAlignment: -1,
            child: FadeTransition(opacity: anim, child: child),
          ),
          child: track == null
              ? const SizedBox.shrink()
              : _Bar(state: state, key: ValueKey(track.id)),
        );
      },
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({super.key, required this.state});
  final PlayerState state;

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    final track = state.track!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Container(
        padding: const EdgeInsets.fromLTRB(7, 7, 10, 7),
        decoration: BoxDecoration(
          color: v.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: v.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.16),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Row(
          children: [
            SizedBox(
              width: 38,
              height: 38,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ProceduralCover(seed: track.coverSeed, radius: 10),
                  if (state.isPlaying)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.32),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Center(
                        child: EqualizerBars(color: Colors.white, height: 16),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    track.title ?? track.prompt,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 5),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: state.progress.clamp(0.0, 1.0).toDouble(),
                      minHeight: 3,
                      backgroundColor: v.surface2,
                      valueColor: AlwaysStoppedAnimation(v.primary),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            _PlayButton(
              isPlaying: state.isPlaying,
              buffering: state.buffering,
              onTap: () => context.read<PlayerCubit>().toggle(),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlayButton extends StatelessWidget {
  const _PlayButton({required this.isPlaying, required this.onTap, this.buffering = false});
  final bool isPlaying;
  final bool buffering;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: v.primary, shape: BoxShape.circle),
        child: buffering
            ? SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2.2, color: v.onPrimary),
              )
            : Icon(
                isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: v.onPrimary,
                size: 22,
              ),
      ),
    );
  }
}
