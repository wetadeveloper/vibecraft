import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../core/di/injection_container.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/routes/app_router.dart';
import '../../core/theme/app_colors.dart';
import 'widgets/aurora_background.dart';
import 'widgets/onboarding_hero.dart';
import 'widgets/onboarding_indicator.dart';

/// Static, localisation-independent config for each onboarding page.
class _PageSpec {
  const _PageSpec({required this.icon});
  final IconData icon;
}

const _pages = <_PageSpec>[
  _PageSpec(icon: Icons.auto_awesome),
  _PageSpec(icon: Icons.graphic_eq),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  double _page = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      setState(() => _page = _controller.page ?? 0);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _isLast => _page.round() >= _pages.length - 1;

  void _next() {
    if (_isLast) {
      _finish();
    } else {
      _controller.nextPage(
        duration: AppDurations.animationNormal,
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _finish() async {
    await sl<SharedPreferences>().setBool(
      StorageConstants.onboardingCompleted,
      true,
    );
    if (mounted) context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final titles = [l10n.onbTitle1, l10n.onbTitle2];
    final subtitles = [l10n.onbSubtitle1, l10n.onbSubtitle2];

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Stack(
        children: [
          const Positioned.fill(
            child: AuroraBackground(
              colors: [AppColors.sparkEnd, AppColors.sparkStart, AppColors.waveCool],
            ),
          ),
          // Vignette so text stays legible over the moving aurora.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.backgroundDark.withValues(alpha: 0.1),
                    AppColors.backgroundDark.withValues(alpha: 0.85),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _SkipButton(visible: !_isLast, onTap: _finish),
                // ── Per-page animated hero (crossfades on swipe) ───
                Expanded(
                  flex: 5,
                  child: _HeroDeck(page: _page),
                ),
                // ── Swipeable message blocks ───────────────────────
                Expanded(
                  flex: 4,
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: _pages.length,
                    itemBuilder: (context, i) => _MessageBlock(
                      reveal: (1 - (_page - i).abs()).clamp(0.0, 1.0),
                      icon: _pages[i].icon,
                      title: titles[i],
                      subtitle: subtitles[i],
                    ),
                  ),
                ),
                // ── Indicator + CTA ────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  child: Column(
                    children: [
                      OnboardingIndicator(count: _pages.length, progress: _page),
                      const SizedBox(height: 24),
                      _SparkButton(
                        label: _isLast ? l10n.onbStart : l10n.onbNext,
                        onTap: _next,
                      ),
                    ],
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

/// Stacks both page heroes and crossfades between them as the user swipes.
/// The off-screen hero is dropped entirely once hidden so its ticker stops.
class _HeroDeck extends StatelessWidget {
  const _HeroDeck({required this.page});
  final double page;

  @override
  Widget build(BuildContext context) {
    final firstOpacity = (1 - page).clamp(0.0, 1.0);
    final secondOpacity = page.clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (firstOpacity > 0.01)
            Opacity(opacity: firstOpacity, child: const TypingWaveHero()),
          if (secondOpacity > 0.01)
            Opacity(opacity: secondOpacity, child: const RingPlayHero()),
        ],
      ),
    );
  }
}

class _MessageBlock extends StatelessWidget {
  const _MessageBlock({
    required this.reveal,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final double reveal;
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: reveal,
      child: Transform.translate(
        offset: Offset(0, (1 - reveal) * 28),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.sparkMid.withValues(alpha: 0.4),
                  ),
                  color: AppColors.sparkMid.withValues(alpha: 0.10),
                ),
                child: Icon(icon, color: AppColors.sparkStart, size: 22),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                style: context.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                subtitle,
                style: context.textTheme.bodyLarge?.copyWith(
                  height: 1.5,
                  color: Colors.white.withValues(alpha: 0.66),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkipButton extends StatelessWidget {
  const _SkipButton({required this.visible, required this.onTap});
  final bool visible;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: AnimatedOpacity(
        duration: AppDurations.animationFast,
        opacity: visible ? 1 : 0,
        child: Padding(
          padding: const EdgeInsets.only(right: 12, top: 4),
          child: TextButton(
            onPressed: visible ? onTap : null,
            child: Text(
              context.l10n.onbSkip,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
            ),
          ),
        ),
      ),
    );
  }
}

/// Full-width gradient CTA with a soft spark glow.
class _SparkButton extends StatelessWidget {
  const _SparkButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          height: 58,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: AppColors.primaryGradient(),
            boxShadow: [
              BoxShadow(
                color: AppColors.sparkMid.withValues(alpha: 0.45),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Center(
            child: AnimatedSwitcher(
              duration: AppDurations.animationFast,
              child: Text(
                label,
                key: ValueKey(label),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
