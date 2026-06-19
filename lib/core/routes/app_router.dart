import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../di/injection_container.dart';
import '../../presentation/onboarding/onboarding_screen.dart';
import '../../presentation/shared/shared_track_screen.dart';
import '../../presentation/shell/main_shell.dart';
import '../../presentation/splash/splash_screen.dart';

/// Route name constants.
class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String home = '/home';

  /// Public shared-track viewer, e.g. `/s/abc123` (K14.3). Auth-free.
  static const String sharedPrefix = '/s/';
}

/// GoRouter configuration.
class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    redirect: _redirect,
    routes: _routes,
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('Page not found: ${state.error}')),
    ),
  );

  /// First-run gate: send users through onboarding until it's completed.
  /// Splash owns its own routing (brand pause → flag check), so it's exempt
  /// here; redirect only guards direct navigation into onboarding/home.
  static String? _redirect(BuildContext context, GoRouterState state) {
    final done =
        sl<SharedPreferences>().getBool(StorageConstants.onboardingCompleted) ??
        false;
    final loc = state.matchedLocation;

    // Public shared-track links (K14.3) bypass the onboarding gate entirely —
    // a third party opening `/s/:id` must never be bounced to onboarding/home.
    if (loc.startsWith(AppRoutes.sharedPrefix)) return null;
    if (loc == AppRoutes.splash) return null;
    if (!done && loc != AppRoutes.onboarding) return AppRoutes.onboarding;
    if (done && loc == AppRoutes.onboarding) return AppRoutes.home;
    return null;
  }

  static final List<RouteBase> _routes = [
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: AppRoutes.onboarding,
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: AppRoutes.home,
      builder: (context, state) => const MainShell(),
    ),
    // Public shared-track viewer (K14.3) — auth-free, redirect-exempt above.
    GoRoute(
      path: '/s/:id',
      builder: (context, state) =>
          SharedTrackScreen(shareId: state.pathParameters['id']!),
    ),
  ];
}
