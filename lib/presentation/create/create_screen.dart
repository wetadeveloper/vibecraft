import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/extensions/context_extensions.dart';
import '../common/widgets/vibe_logo.dart';
import '../home/widgets/home_widgets.dart';
import '../paywall/paywall_screen.dart';
import '../studio/studio_cubit.dart';

/// Create tab — a focused, full-bleed composer. Same [StudioCubit.generate]
/// path as Home; feedback is surfaced as a snackbar.
class CreateScreen extends StatelessWidget {
  const CreateScreen({super.key});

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
          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
              children: [
                Row(
                  children: [
                    const VibeLogoMark(size: 30),
                    const SizedBox(width: 10),
                    Text(l10n.createTitle,
                        style: context.textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800)),
                    const Spacer(),
                    CreditBadge(
                      credits: state.profile.credits,
                      isPro: state.profile.isPro,
                      onTap: () => _openPaywall(context),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(l10n.createSubtitle,
                    style: context.textTheme.bodyMedium?.copyWith(color: v.textMuted)),
                const SizedBox(height: 20),
                PromptComposer(
                  hasCredits: state.hasCredits,
                  minLines: 5,
                ),
                if (!state.hasCredits) ...[
                  const SizedBox(height: 16),
                  UpsellCard(onBuy: () => _openPaywall(context)),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
