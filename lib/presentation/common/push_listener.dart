import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/di/injection_container.dart';
import '../../core/extensions/context_extensions.dart';
import '../../domain/services/push_service.dart';
import '../player/player_cubit.dart';
import '../studio/studio_cubit.dart';

/// Surfaces incoming pushes inside the app (MASTER_PLAN K9):
///   • foreground  → in-app SnackBar with a "Listen" action (the OS hides the
///                   tray notification while the app is open),
///   • tap (background/terminated) → load the matching track into the player.
///
/// Mounted inside [MaterialApp]'s builder so it sits under both the cubit
/// providers and the [ScaffoldMessenger]. No-ops on the demo backend, where the
/// [PushService] streams are empty.
class PushListener extends StatefulWidget {
  const PushListener({required this.child, super.key});

  final Widget child;

  @override
  State<PushListener> createState() => _PushListenerState();
}

class _PushListenerState extends State<PushListener> {
  final PushService _push = sl<PushService>();
  StreamSubscription<PushMessage>? _foregroundSub;
  StreamSubscription<PushMessage>? _openedSub;

  @override
  void initState() {
    super.initState();
    if (!_push.isAvailable) return;
    _foregroundSub = _push.onForeground.listen(_showBanner);
    _openedSub = _push.onOpened.listen(_openTrack);
    // A tap that cold-launched the app (terminated → running).
    _push.initialMessage().then((msg) {
      if (msg != null) _openTrack(msg);
    });
  }

  void _showBanner(PushMessage msg) {
    if (!mounted) return;
    final l10n = context.l10n;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(msg.body ?? l10n.pushReadyForeground),
          action: msg.generationId == null
              ? null
              : SnackBarAction(
                  label: l10n.pushListenAction,
                  onPressed: () => _openTrack(msg),
                ),
        ),
      );
  }

  void _openTrack(PushMessage msg) {
    final id = msg.generationId;
    if (id == null || !mounted) return;
    final track = context.read<StudioCubit>().generationById(id);
    if (track != null && track.isReady) {
      context.read<PlayerCubit>().play(track);
    }
  }

  @override
  void dispose() {
    _foregroundSub?.cancel();
    _openedSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
