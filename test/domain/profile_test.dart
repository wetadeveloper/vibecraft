import 'package:flutter_test/flutter_test.dart';
import 'package:vibecraft/domain/entities/profile.dart';

/// K12.1 — timed Pro. `isPro` must reflect `proExpiresAt` so the client treats
/// a lapsed subscription as non-Pro immediately, before the daily cron runs.
void main() {
  Profile base({bool isPro = false, DateTime? proExpiresAt}) => Profile(
    displayName: 'Misafir',
    credits: 0,
    totalCreations: 0,
    isPro: isPro,
    proExpiresAt: proExpiresAt,
  );

  group('isPro getter', () {
    test('non-expiring grant (flag set, no expiry) is Pro', () {
      expect(base(isPro: true).isPro, isTrue);
    });

    test('future expiry keeps Pro active', () {
      final p = base(
        isPro: true,
        proExpiresAt: DateTime.now().add(const Duration(days: 1)),
      );
      expect(p.isPro, isTrue);
    });

    test('past expiry is non-Pro even while the stored flag is still true', () {
      final p = base(
        isPro: true,
        proExpiresAt: DateTime.now().subtract(const Duration(minutes: 1)),
      );
      expect(p.isPro, isFalse);
    });

    test('flag false is never Pro regardless of expiry', () {
      final p = base(
        proExpiresAt: DateTime.now().add(const Duration(days: 30)),
      );
      expect(p.isPro, isFalse);
    });
  });

  group('hasCredits', () {
    test('an expired Pro with no credits has none left', () {
      final p = base(
        isPro: true,
        proExpiresAt: DateTime.now().subtract(const Duration(days: 1)),
      );
      expect(p.hasCredits, isFalse);
    });

    test('an active Pro with no credits still has credits (unlimited)', () {
      final p = base(
        isPro: true,
        proExpiresAt: DateTime.now().add(const Duration(days: 1)),
      );
      expect(p.hasCredits, isTrue);
    });
  });

  test('copyWith preserves proExpiresAt and the raw flag', () {
    final expiry = DateTime.now().add(const Duration(days: 7));
    final p = base(isPro: true, proExpiresAt: expiry).copyWith(credits: 5);
    expect(p.credits, 5);
    expect(p.isPro, isTrue);
    expect(p.proExpiresAt, expiry);
  });
}
