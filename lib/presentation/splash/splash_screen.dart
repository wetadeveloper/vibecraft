import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../core/di/injection_container.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/routes/app_router.dart';
import '../auth/auth_cubit.dart';
import '../common/widgets/vibe_logo.dart';
import '../onboarding/widgets/spectrum_waveform.dart';

/// Brand moment + boot gate. Holds for a beat (the "spellbound" pause), then
/// routes to onboarding (first run) or straight to home.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  /// Minimum brand pause so the splash doesn't flash when auth resolves fast.
  static const _brandPause = Duration(milliseconds: 1800);

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    final auth = context.read<AuthCubit>();
    // Hold the brand moment and the (silent) anonymous session in parallel;
    // route only once both have settled.
    await Future.wait([
      Future<void>.delayed(_brandPause),
      _awaitAuth(auth),
    ]);
    if (!mounted) return;

    final done =
        sl<SharedPreferences>().getBool(StorageConstants.onboardingCompleted) ??
        false;
    context.go(done ? AppRoutes.home : AppRoutes.onboarding);
  }

  Future<void> _awaitAuth(AuthCubit auth) async {
    if (auth.state.isResolved) return;
    await auth.stream.firstWhere((s) => s.isResolved);
  }

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    return Scaffold(
      backgroundColor: v.bg,
      body: Stack(
        children: [
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: v.border, width: 2.5),
                  ),
                  child: VibeLogoMark(size: 56),
                ),
                const SizedBox(height: 22),
                Text(
                  'vibecraft',
                  style: context.textTheme.displaySmall?.copyWith(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  context.l10n.tagline,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: v.textMuted,
                  ),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: 240,
                  height: 72,
                  child: Opacity(
                    opacity: 0.7,
                    child: SpectrumWaveform(
                      barCount: 32,
                      colors: [v.primary, v.wave, v.primary],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 64,
            child: Column(
              children: [
                _IndeterminateBar(track: v.surface2, fill: v.primary),
                const SizedBox(height: 13),
                Text(
                  context.l10n.splashLoading,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: v.textMuted,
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

/// Thin sliding indeterminate progress bar (design's `@keyframes load`).
class _IndeterminateBar extends StatefulWidget {
  const _IndeterminateBar({required this.track, required this.fill});
  final Color track;
  final Color fill;

  @override
  State<_IndeterminateBar> createState() => _IndeterminateBarState();
}

class _IndeterminateBarState extends State<_IndeterminateBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const width = 130.0;
    const segment = 0.34;
    return Center(
      child: Container(
        width: width,
        height: 4,
        decoration: BoxDecoration(
          color: widget.track,
          borderRadius: BorderRadius.circular(3),
        ),
        clipBehavior: Clip.hardEdge,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final x = (-segment) + _c.value * (1 + segment * 2);
            return Align(
              alignment: Alignment(x * 2 - 1, 0),
              child: FractionallySizedBox(
                widthFactor: segment,
                child: Container(
                  decoration: BoxDecoration(
                    color: widget.fill,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
