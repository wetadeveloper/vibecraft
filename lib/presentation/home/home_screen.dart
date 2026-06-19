import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/extensions/context_extensions.dart';
import '../paywall/paywall_screen.dart';
import '../studio/studio_cubit.dart';
import 'widgets/home_widgets.dart';

/// Home — the demo centrepiece (MASTER_PLAN §1.3, screen 4).
///
/// Greeting + credits, the prompt composer, the user's creations, and
/// inspiration templates. Reads everything from [StudioCubit]; one-shot
/// feedback surfaces as a snackbar.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _promptCtrl = TextEditingController();
  bool _hasChallenge = false;

  @override
  void dispose() {
    _promptCtrl.dispose();
    super.dispose();
  }

  void _fillPrompt(String prompt) {
    _promptCtrl.text = prompt;
    _promptCtrl.selection = TextSelection.collapsed(offset: prompt.length);
  }

  void _openPaywall(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const PaywallScreen(), fullscreenDialog: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    final l10n = context.l10n;

    return BlocListener<StudioCubit, StudioState>(
      listenWhen: (a, b) => b.feedback != null && a.feedback != b.feedback,
      listener: (context, state) {
        final msg = switch (state.feedback!) {
          StudioFeedback.started => l10n.generationStarted,
          StudioFeedback.invalidPrompt => l10n.promptTooShort,
          StudioFeedback.noCredits => l10n.creditsOut,
        };
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating));
        context.read<StudioCubit>().clearFeedback();
      },
      child: BlocBuilder<StudioCubit, StudioState>(
        builder: (context, state) {
          final greeting = greetingFor(l10n);
          return SafeArea(
            bottom: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                _Reveal(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(greeting,
                                style: context.textTheme.bodyMedium?.copyWith(color: v.textMuted)),
                            const SizedBox(height: 2),
                            Text(
                              state.isEmpty ? l10n.homeHeadlineEmpty : l10n.homeHeadline,
                              style: context.textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ],
                        ),
                      ),
                      CreditBadge(
                        credits: state.profile.credits,
                        isPro: state.profile.isPro,
                        onTap: () => _openPaywall(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                _Reveal(
                  delay: const Duration(milliseconds: 70),
                  child: _ComposerGlow(
                    child: PromptComposer(hasCredits: state.hasCredits, controller: _promptCtrl),
                  ),
                ),
                if (!state.hasCredits) ...[
                  const SizedBox(height: 14),
                  _Reveal(
                    delay: const Duration(milliseconds: 120),
                    child: UpsellCard(onBuy: () => _openPaywall(context)),
                  ),
                ],
                if (_hasChallenge) ...[
                  const SizedBox(height: 22),
                  SectionHeader(title: l10n.challengeSectionTitle),
                  const SizedBox(height: 10),
                ],
                _Reveal(
                  delay: const Duration(milliseconds: 130),
                  child: DailyChallengeCard(
                    onPick: _fillPrompt,
                    onLoaded: (has) {
                      if (mounted && has != _hasChallenge) {
                        setState(() => _hasChallenge = has);
                      }
                    },
                  ),
                ),
                const SizedBox(height: 26),
                if (state.isEmpty)
                  _Reveal(delay: const Duration(milliseconds: 150), child: _EmptyState())
                else ...[
                  SectionHeader(title: l10n.yourCreations),
                  const SizedBox(height: 12),
                  _Reveal(
                    delay: const Duration(milliseconds: 150),
                    child: SizedBox(
                      height: 232,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: state.generations.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (_, i) => GenerationCard(gen: state.generations[i]),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 26),
                SectionHeader(title: l10n.inspiration),
                const SizedBox(height: 12),
                _Reveal(
                  delay: const Duration(milliseconds: 210),
                  child: InspirationRow(onPick: _fillPrompt),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// One-shot entrance: fades + slides its child up after [delay]. Plays once on
/// first build (state survives parent rebuilds), giving Home a staggered,
/// "alive" reveal instead of popping in flat.
class _Reveal extends StatefulWidget {
  const _Reveal({required this.child, this.delay = Duration.zero});
  final Widget child;
  final Duration delay;

  @override
  State<_Reveal> createState() => _RevealState();
}

class _RevealState extends State<_Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 460),
  );
  late final Animation<double> _fade =
      CurvedAnimation(parent: _c, curve: Curves.easeOut);
  late final Animation<Offset> _slide = Tween(
    begin: const Offset(0, 0.07),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _c, curve: Curves.easeOutCubic));

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(widget.delay, () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

/// Soft, slowly breathing primary halo behind the composer so the app's main
/// action feels warm and alive rather than a static box.
class _ComposerGlow extends StatefulWidget {
  const _ComposerGlow({required this.child});
  final Widget child;

  @override
  State<_ComposerGlow> createState() => _ComposerGlowState();
}

class _ComposerGlowState extends State<_ComposerGlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, _) {
                final t = _c.value;
                return Container(
                  margin: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: v.primary.withValues(alpha: 0.08 + 0.10 * t),
                        blurRadius: 22 + 18 * t,
                        spreadRadius: -8,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      decoration: BoxDecoration(
        color: v.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: v.border),
      ),
      child: Column(
        children: [
          Icon(Icons.graphic_eq_rounded, size: 40, color: v.primary),
          const SizedBox(height: 14),
          Text(l10n.emptyTitle,
              style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(
            l10n.emptyBody,
            textAlign: TextAlign.center,
            style: context.textTheme.bodyMedium?.copyWith(color: v.textMuted),
          ),
        ],
      ),
    );
  }
}
