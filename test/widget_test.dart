// Sanity tests for the foundation skeleton.
//
// Full widget/navigation tests (page transitions, onboarding flag, redirect)
// land in K4 — they need DI + platform channel mocks. Keep this green so
// `flutter test` passes on a clean foundation.

import 'package:flutter_test/flutter_test.dart';
import 'package:vibecraft/core/routes/app_router.dart';

void main() {
  group('AppRoutes', () {
    test('exposes the foundation route paths', () {
      expect(AppRoutes.splash, '/');
      expect(AppRoutes.onboarding, '/onboarding');
      expect(AppRoutes.home, '/home');
    });
  });
}
