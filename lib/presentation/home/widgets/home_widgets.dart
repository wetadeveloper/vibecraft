import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injection_container.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../domain/entities/challenge.dart';
import '../../../domain/entities/generation.dart';
import '../../../domain/entities/mood.dart';
import '../../../domain/entities/profile.dart';
import '../../../domain/repositories/challenge_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../../common/mood_x.dart';
import '../../common/push_permission.dart';
import '../../common/widgets/equalizer_bars.dart';
import '../../common/widgets/procedural_cover.dart';
import '../../player/player_cubit.dart';
import '../../studio/studio_cubit.dart';

/// Time-of-day greeting (MASTER_PLAN §1.3, screen 4).
String greetingFor(AppLocalizations l10n, [DateTime? now]) {
  final h = (now ?? DateTime.now()).hour;
  if (h < 12) return l10n.greetingMorning;
  if (h < 18) return l10n.greetingAfternoon;
  return l10n.greetingEvening;
}

/// Remaining-credits pill. Switches to the danger tone at zero.
class CreditBadge extends StatelessWidget {
  const CreditBadge({super.key, required this.credits, this.isPro = false, this.onTap});
  final int credits;
  final bool isPro;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    final out = !isPro && credits <= 0;
    final fg = out ? v.danger : v.primary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: fg.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: fg.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(isPro ? Icons.all_inclusive_rounded : Icons.bolt_rounded, size: 16, color: fg),
            const SizedBox(width: 4),
            Text(
              isPro ? '∞' : '$credits/${Profile.startingCredits}',
              // Design: the count uses --text (readable on both themes); only the
              // icon / wash carry the accent. Primary-on-cream failed contrast.
              style: context.textTheme.labelMedium?.copyWith(
                color: out ? v.danger : v.text,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Row title + optional trailing action ("See all").
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.actionLabel, this.onAction});
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: context.vibe.primary,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: const Size(0, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(actionLabel!),
          ),
      ],
    );
  }
}

/// Horizontal mood selector. Selected chip uses the primary fill.
class MoodChips extends StatelessWidget {
  const MoodChips({super.key, required this.selected, required this.onSelect});
  final Mood selected;
  final ValueChanged<Mood> onSelect;

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    final l10n = context.l10n;
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: Mood.values.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final mood = Mood.values[i];
          final active = mood == selected;
          return GestureDetector(
            onTap: () => onSelect(mood),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: active ? v.primary : v.surface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: active ? v.primary : v.border),
              ),
              child: Text(
                mood.label(l10n),
                style: context.textTheme.labelLarge?.copyWith(
                  color: active ? v.onPrimary : v.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Prompt textarea + mood chips + Generate CTA. Shared by Home and Create.
///
/// Self-contained: owns the field, talks to [StudioCubit.generate], and clears
/// on a successful start. Pass [externalText] to inject an inspiration template.
class PromptComposer extends StatefulWidget {
  const PromptComposer({
    super.key,
    required this.hasCredits,
    this.minLines = 3,
    this.autofocus = false,
    this.controller,
  });

  final bool hasCredits;
  final int minLines;
  final bool autofocus;
  final TextEditingController? controller;

  @override
  State<PromptComposer> createState() => _PromptComposerState();
}

class _PromptComposerState extends State<PromptComposer> {
  late final TextEditingController _ctrl = widget.controller ?? TextEditingController();
  Mood _mood = Mood.chill;

  @override
  void dispose() {
    if (widget.controller == null) _ctrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _ctrl.text;
    // Ask for notification permission once, right before the first real
    // generation (MASTER_PLAN K3). No-op on the demo backend / after the first.
    if (widget.hasCredits && text.trim().length >= 3) {
      await maybePromptForPush(context);
    }
    if (!mounted) return;
    context.read<StudioCubit>().generate(prompt: text, mood: _mood);
    if (widget.hasCredits && text.trim().length >= 3) {
      _ctrl.clear();
      context.hideKeyboard();
    }
  }

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    final l10n = context.l10n;
    final hintStyle = context.textTheme.bodyLarge?.copyWith(color: v.textMuted);
    final examples = [
      l10n.inspiration1,
      l10n.inspiration2,
      l10n.inspiration3,
      l10n.inspiration4,
      l10n.inspiration5,
      l10n.inspiration6,
    ];
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: v.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: v.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              TextField(
                controller: _ctrl,
                autofocus: widget.autofocus,
                minLines: widget.minLines,
                maxLines: 6,
                maxLength: 200,
                textInputAction: TextInputAction.newline,
                style: context.textTheme.bodyLarge,
                decoration: const InputDecoration(
                  // Live, self-typing placeholder lives in the overlay below.
                  hintText: '',
                  border: InputBorder.none,
                  counterText: '',
                  isCollapsed: true,
                ),
              ),
              // Animated "ghost" hint: keeps suggesting prompts while empty.
              Positioned(
                left: 0,
                top: 0,
                right: 0,
                child: IgnorePointer(
                  child: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _ctrl,
                    builder: (context, value, _) => value.text.isEmpty
                        ? _AnimatedHint(phrases: examples, style: hintStyle)
                        : const SizedBox.shrink(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          MoodChips(selected: _mood, onSelect: (m) => setState(() => _mood = m)),
          const SizedBox(height: 14),
          _GenerateButton(enabled: widget.hasCredits, onTap: _submit),
        ],
      ),
    );
  }
}

/// Self-typing placeholder: cycles through realistic example prompts with a
/// typewriter effect + blinking caret, so the empty composer feels alive and
/// gently suggests what to write. Hidden the moment the user types.
class _AnimatedHint extends StatefulWidget {
  const _AnimatedHint({required this.phrases, required this.style});
  final List<String> phrases;
  final TextStyle? style;

  @override
  State<_AnimatedHint> createState() => _AnimatedHintState();
}

class _AnimatedHintState extends State<_AnimatedHint>
    with SingleTickerProviderStateMixin {
  int _i = 0;
  int _len = 0;
  bool _deleting = false;
  Timer? _t;

  late final AnimationController _caret = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void initState() {
    super.initState();
    _step();
  }

  @override
  void dispose() {
    _t?.cancel();
    _caret.dispose();
    super.dispose();
  }

  void _step() {
    final phrase = widget.phrases[_i % widget.phrases.length];
    Duration delay;
    if (!_deleting) {
      if (_len < phrase.length) {
        _len++;
        delay = const Duration(milliseconds: 52);
      } else {
        _deleting = true;
        delay = const Duration(milliseconds: 1600); // hold the full phrase
      }
    } else {
      if (_len > 0) {
        _len--;
        delay = const Duration(milliseconds: 22);
      } else {
        _deleting = false;
        _i = (_i + 1) % widget.phrases.length;
        delay = const Duration(milliseconds: 320);
      }
    }
    if (mounted) setState(() {});
    _t = Timer(delay, _step);
  }

  @override
  Widget build(BuildContext context) {
    final phrase = widget.phrases[_i % widget.phrases.length];
    final shown = phrase.substring(0, _len.clamp(0, phrase.length));
    final caretColor = context.vibe.primary;
    final fontSize = widget.style?.fontSize ?? 16;

    return Text.rich(
      TextSpan(
        style: widget.style,
        children: [
          TextSpan(text: shown),
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: AnimatedBuilder(
              animation: _caret,
              builder: (context, _) => Opacity(
                opacity: _caret.value < 0.5 ? 1 : 0,
                child: Container(
                  width: 2,
                  height: fontSize * 1.15,
                  margin: const EdgeInsets.only(left: 1),
                  decoration: BoxDecoration(
                    color: caretColor,
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GenerateButton extends StatelessWidget {
  const _GenerateButton({required this.enabled, required this.onTap});
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    final l10n = context.l10n;
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Material(
        color: v.primary,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.auto_awesome_rounded, color: v.onPrimary, size: 20),
                const SizedBox(width: 8),
                Text(
                  l10n.generate,
                  style: context.textTheme.titleSmall?.copyWith(
                    color: v.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: v.onPrimary.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    l10n.generateCost(1),
                    style: context.textTheme.labelSmall?.copyWith(
                      color: v.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A creation card across its three states: ready · composing · failed.
class GenerationCard extends StatelessWidget {
  const GenerationCard({super.key, required this.gen, this.width = 168});
  final Generation gen;
  final double width;

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    final l10n = context.l10n;
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: v.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: v.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (gen.isReady)
                  ProceduralCover(seed: gen.coverSeed, radius: 0)
                else
                  ColoredBox(color: v.surface2),
                if (gen.isProcessing) _ComposingOverlay(),
                if (gen.isFailed)
                  Center(child: Icon(Icons.error_outline_rounded, color: v.danger, size: 28)),
                if (gen.isReady)
                  Positioned(
                    right: 8,
                    bottom: 8,
                    child: _PlayChip(track: gen),
                  ),
                if (gen.isReady)
                  Positioned(
                    left: 8,
                    top: 8,
                    child: _CardActions(gen: gen),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  gen.isReady ? (gen.title ?? gen.prompt) : gen.prompt,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 3),
                Text(
                  gen.isProcessing
                      ? l10n.composing
                      : gen.isFailed
                          ? l10n.generationFailed
                          : l10n.trackMeta(gen.mood.label(l10n), gen.durationLabel),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: gen.isFailed ? v.danger : v.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ComposingOverlay extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    return Center(
      child: SizedBox(
        width: 26,
        height: 26,
        child: CircularProgressIndicator(strokeWidth: 2.4, color: v.primary),
      ),
    );
  }
}

class _PlayChip extends StatelessWidget {
  const _PlayChip({required this.track});
  final Generation track;

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    return BlocBuilder<PlayerCubit, PlayerState>(
      buildWhen: (a, b) {
        final wasThis = a.track?.id == track.id;
        final isThis = b.track?.id == track.id;
        return wasThis || isThis;
      },
      builder: (context, state) {
        final isCurrent = state.track?.id == track.id;
        final isPlaying = isCurrent && state.isPlaying;
        return Material(
          color: v.surface.withValues(alpha: 0.92),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => context.read<PlayerCubit>().play(track),
            child: Padding(
              padding: const EdgeInsets.all(7),
              child: SizedBox(
                width: 20,
                height: 20,
                child: Center(
                  child: isPlaying
                      ? EqualizerBars(color: v.primary, height: 14)
                      : Icon(
                          isCurrent ? Icons.pause_rounded : Icons.play_arrow_rounded,
                          color: v.primary,
                          size: 20,
                        ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Favorite + share controls overlaid on a ready card's cover (K14).
///
/// Favorite toggles through [StudioCubit] (the heart reflects [Generation.favorite],
/// which updates live as the stream re-emits). Share publishes the track and
/// copies the returned public link to the clipboard.
class _CardActions extends StatelessWidget {
  const _CardActions({required this.gen});
  final Generation gen;

  Future<void> _share(BuildContext context) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final url = await context.read<StudioCubit>().shareGeneration(gen.id);
    if (url == null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.shareFailed)));
      return;
    }
    await Clipboard.setData(ClipboardData(text: url));
    messenger.showSnackBar(SnackBar(content: Text(l10n.shareLinkCopied)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _CircleIconButton(
          icon: gen.favorite
              ? Icons.favorite_rounded
              : Icons.favorite_border_rounded,
          tint: gen.favorite,
          tooltip: gen.favorite ? l10n.favoriteRemove : l10n.favoriteAdd,
          onTap: () => context.read<StudioCubit>().toggleFavorite(gen.id),
        ),
        const SizedBox(width: 6),
        _CircleIconButton(
          icon: Icons.ios_share_rounded,
          tooltip: l10n.shareTrack,
          onTap: () => _share(context),
        ),
      ],
    );
  }
}

/// Small circular glass button used for the on-cover card actions.
class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.onTap,
    required this.tooltip,
    this.tint = false,
  });
  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;

  /// When true the icon uses the danger/accent tone (favorited heart).
  final bool tint;

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    return Material(
      color: v.surface.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Tooltip(
          message: tooltip,
          child: Padding(
            padding: const EdgeInsets.all(7),
            child: Icon(
              icon,
              size: 18,
              color: tint ? v.danger : v.text,
            ),
          ),
        ),
      ),
    );
  }
}

/// "Theme of the day" card (K15.2). Loads today's [Challenge] once and, on tap,
/// preloads its prompt into the composer via [onPick]. Renders nothing while
/// loading or when no challenge is published — the section header should be
/// gated on [hasData] by the parent, so this also reports load state up.
class DailyChallengeCard extends StatefulWidget {
  const DailyChallengeCard({
    super.key,
    required this.onPick,
    this.onLoaded,
  });

  /// Called with the localized prompt when the card is tapped.
  final ValueChanged<String> onPick;

  /// Notifies the parent whether a challenge exists (so it can show/hide the
  /// surrounding section header).
  final ValueChanged<bool>? onLoaded;

  @override
  State<DailyChallengeCard> createState() => _DailyChallengeCardState();
}

class _DailyChallengeCardState extends State<DailyChallengeCard> {
  late final Future<Challenge?> _future = sl<ChallengeRepository>().today();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Challenge?>(
      future: _future,
      builder: (context, snap) {
        final challenge = snap.data;
        if (snap.connectionState == ConnectionState.done) {
          widget.onLoaded?.call(challenge != null);
        }
        if (challenge == null) return const SizedBox.shrink();
        return _ChallengeBody(challenge: challenge, onPick: widget.onPick);
      },
    );
  }
}

class _ChallengeBody extends StatelessWidget {
  const _ChallengeBody({required this.challenge, required this.onPick});
  final Challenge challenge;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final prompt = challenge.prompt(locale);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => onPick(prompt),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [v.primary.withValues(alpha: 0.16), v.surface],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: v.primary.withValues(alpha: 0.3)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: v.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.auto_awesome_rounded, color: v.primary, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      challenge.title(locale),
                      style: context.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '“$prompt”',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodyMedium?.copyWith(color: v.textMuted),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(Icons.north_east_rounded, size: 15, color: v.primary),
                        const SizedBox(width: 5),
                        Text(
                          l10n.challengeTapHint,
                          style: context.textTheme.labelMedium?.copyWith(
                            color: v.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tap-to-fill inspiration template chips.
class InspirationRow extends StatelessWidget {
  const InspirationRow({super.key, required this.onPick});
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    final l10n = context.l10n;
    final prompts = [l10n.inspiration1, l10n.inspiration2, l10n.inspiration3];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final p in prompts)
          ActionChip(
            label: Text(p),
            onPressed: () => onPick(p),
            backgroundColor: v.surface,
            side: BorderSide(color: v.border),
            labelStyle: context.textTheme.labelLarge?.copyWith(color: v.text),
            avatar: Icon(Icons.north_east_rounded, size: 15, color: v.primary),
          ),
      ],
    );
  }
}

/// Upsell card shown when credits run out → routes to the paywall (K10).
class UpsellCard extends StatelessWidget {
  const UpsellCard({super.key, this.onBuy});
  final VoidCallback? onBuy;

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [v.primary.withValues(alpha: 0.14), v.surface],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: v.primary.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.upsellTitle,
              style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(l10n.upsellBody, style: context.textTheme.bodyMedium?.copyWith(color: v.textMuted)),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(
              onPressed: onBuy,
              style: FilledButton.styleFrom(
                backgroundColor: v.primary,
                foregroundColor: v.onPrimary,
              ),
              child: Text(l10n.buyCredits),
            ),
          ),
        ],
      ),
    );
  }
}
