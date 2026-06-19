import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../core/di/injection_container.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/language/language_cubit.dart';
import '../../core/routes/app_router.dart';
import '../../core/theme/theme_cubit.dart';
import '../common/widgets/vibe_logo.dart';
import '../paywall/paywall_screen.dart';
import '../studio/studio_cubit.dart';

/// Profile — guest identity, credit/creation stats, and the app-wide appearance
/// + language controls (MASTER_PLAN K8 / §7). Theme & language are wired to the
/// existing [ThemeCubit] / [LanguageCubit], so the light/dark demo lives here.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    final l10n = context.l10n;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          Text(l10n.profileTitle,
              style: context.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 18),
          // Identity
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: v.primary.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                  border: Border.all(color: v.primary.withValues(alpha: 0.35)),
                ),
                child: const Center(child: VibeLogoMark(size: 30)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: BlocBuilder<StudioCubit, StudioState>(
                  buildWhen: (a, b) => a.profile.displayName != b.profile.displayName,
                  builder: (context, state) {
                    final name = state.profile.displayName;
                    return Row(
                      children: [
                        Flexible(
                          child: Text(
                            name.isEmpty ? l10n.profileGuest : name,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: 4),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          iconSize: 20,
                          tooltip: l10n.profileEditName,
                          icon: Icon(Icons.edit_outlined, color: v.textMuted),
                          onPressed: () => _editName(context, name),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          // Stats
          BlocBuilder<StudioCubit, StudioState>(
            builder: (context, state) => Row(
              children: [
                Expanded(
                  child: _StatTile(
                    icon: Icons.bolt_rounded,
                    value: '${state.profile.credits}',
                    label: l10n.profileCreditsLabel,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatTile(
                    icon: Icons.graphic_eq_rounded,
                    value: '${state.profile.totalCreations}',
                    label: l10n.profileCreationsLabel,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Pro upgrade — always-visible entry into the paywall.
          BlocBuilder<StudioCubit, StudioState>(
            buildWhen: (a, b) => a.profile.isPro != b.profile.isPro,
            builder: (context, state) => _ProCard(isPro: state.profile.isPro),
          ),
          const SizedBox(height: 24),
          // Appearance
          _SettingsGroup(
            title: l10n.profileAppearance,
            child: BlocBuilder<ThemeCubit, ThemeState>(
              builder: (context, state) {
                final cubit = context.read<ThemeCubit>();
                return _SegmentedRow(
                  segments: [
                    (l10n.themeLight, state.isLight, cubit.setLight),
                    (l10n.themeDark, state.isDark, cubit.setDark),
                    (l10n.themeSystem, state.isSystem, cubit.setSystem),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          // Language
          _SettingsGroup(
            title: l10n.profileLanguage,
            child: BlocBuilder<LanguageCubit, LanguageState>(
              builder: (context, state) {
                final cubit = context.read<LanguageCubit>();
                return _SegmentedRow(
                  segments: [
                    ('Türkçe', state.locale.languageCode == 'tr', cubit.setTurkish),
                    ('English', state.locale.languageCode == 'en', cubit.setEnglish),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          // General
          _SettingsGroup(
            title: l10n.profileGeneral,
            child: _SettingsTile(
              icon: Icons.restart_alt_rounded,
              title: l10n.profileResetOnboarding,
              subtitle: l10n.profileResetOnboardingDesc,
              onTap: () => _resetOnboarding(context),
            ),
          ),
        ],
      ),
    );
  }

  /// Prompts for a new display name and persists it via [StudioCubit]. The
  /// repository write flows back through the profile stream, so the header
  /// updates itself — no local state here.
  Future<void> _editName(BuildContext context, String current) async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => _EditNameDialog(initial: current),
    );
    final trimmed = result?.trim() ?? '';
    if (trimmed.isEmpty || !context.mounted) return;
    await context.read<StudioCubit>().renameProfile(trimmed);
  }

  /// Clears the onboarding-seen flag (after confirmation) and sends the user
  /// back through the intro. The router's first-run gate then keeps them there
  /// until they finish again. Tracks/credits are untouched.
  Future<void> _resetOnboarding(BuildContext context) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.profileResetOnboardingTitle),
        content: Text(l10n.profileResetOnboardingBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.profileResetOnboardingConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await sl<SharedPreferences>().setBool(
      StorageConstants.onboardingCompleted,
      false,
    );
    if (context.mounted) context.go(AppRoutes.onboarding);
  }
}

/// Owns its own [TextEditingController] so it's disposed with the dialog route
/// (disposing it manually after `showDialog` returns races the exit animation).
class _EditNameDialog extends StatefulWidget {
  const _EditNameDialog({required this.initial});
  final String initial;

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.profileEditNameTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 40,
        textInputAction: TextInputAction.done,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(hintText: l10n.profileNameHint),
        onSubmitted: (value) => Navigator.of(context).pop(value),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.icon, required this.value, required this.label});
  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      decoration: BoxDecoration(
        color: v.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: v.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: v.primary, size: 22),
          const SizedBox(height: 10),
          Text(value,
              style: context.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(label, style: context.textTheme.bodySmall?.copyWith(color: v.textMuted)),
        ],
      ),
    );
  }
}

/// Upgrade entry point. Tapping (when not Pro) opens the paywall full-screen.
/// When already Pro it collapses into a calm "active" confirmation.
class _ProCard extends StatelessWidget {
  const _ProCard({required this.isPro});
  final bool isPro;

  void _openPaywall(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const PaywallScreen(), fullscreenDialog: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    final l10n = context.l10n;

    if (isPro) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: v.primaryWash(0.12),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: v.primary.withValues(alpha: 0.28)),
        ),
        child: Row(
          children: [
            Icon(Icons.all_inclusive_rounded, color: v.primary, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                l10n.paywallProActive,
                style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      );
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _openPaywall(context),
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [v.primary.withValues(alpha: 0.16), v.surface],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: v.primary.withValues(alpha: 0.32)),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: v.primary,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(Icons.auto_awesome_rounded, color: v.onPrimary, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.upsellTitle,
                      style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.upsellBody,
                      style: context.textTheme.bodySmall?.copyWith(color: v.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right_rounded, color: v.primary, size: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: context.textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w700, color: context.vibe.textMuted)),
        const SizedBox(height: 10),
        child,
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          decoration: BoxDecoration(
            color: v.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: v.border),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
            child: Row(
              children: [
                Icon(icon, color: v.primary, size: 22),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: context.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text(subtitle,
                          style: context.textTheme.bodySmall
                              ?.copyWith(color: v.textMuted)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: v.textMuted, size: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SegmentedRow extends StatelessWidget {
  const _SegmentedRow({required this.segments});

  /// Each: (label, isActive, onTap).
  final List<(String, bool, VoidCallback)> segments;

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: v.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: v.border),
      ),
      child: Row(
        children: [
          for (final (label, active, onTap) in segments)
            Expanded(
              child: GestureDetector(
                onTap: onTap,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: active ? v.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    label,
                    style: context.textTheme.labelLarge?.copyWith(
                      color: active ? v.onPrimary : v.textMuted,
                      fontWeight: FontWeight.w600,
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
