import 'package:flutter_test/flutter_test.dart';
import 'package:vibecraft/data/repositories/mock_profile_repository.dart';
import 'package:vibecraft/domain/entities/profile.dart';
import 'package:vibecraft/domain/entities/promo_reward.dart';

void main() {
  late MockProfileRepository repo;

  setUp(() => repo = MockProfileRepository());
  tearDown(() => repo.dispose());

  test('starts with the default free credit balance', () {
    expect(repo.current.credits, Profile.startingCredits);
    expect(repo.current.totalCreations, 0);
  });

  group('spendCredit', () {
    test('decrements credits and reports success while credits remain', () {
      expect(repo.spendCredit(), isTrue);
      expect(repo.current.credits, Profile.startingCredits - 1);
    });

    test('fails without mutating once credits hit zero', () {
      final empty = MockProfileRepository(credits: 0);
      addTearDown(empty.dispose);

      expect(empty.spendCredit(), isFalse);
      expect(empty.current.credits, 0);
    });

    test('can be drained exactly to zero', () {
      for (var i = 0; i < Profile.startingCredits; i++) {
        expect(repo.spendCredit(), isTrue);
      }
      expect(repo.current.credits, 0);
      expect(repo.spendCredit(), isFalse);
    });
  });

  test('refundCredit returns a spent credit', () {
    repo.spendCredit();
    repo.refundCredit();
    expect(repo.current.credits, Profile.startingCredits);
  });

  test('markCreationSucceeded bumps the count without touching credits', () {
    repo.spendCredit();
    final creditsAfterSpend = repo.current.credits;

    repo.markCreationSucceeded();
    expect(repo.current.totalCreations, 1);
    expect(repo.current.credits, creditsAfterSpend);
  });

  group('updateDisplayName', () {
    test('changes the name and trims surrounding whitespace', () async {
      await repo.updateDisplayName('  Furkan  ');
      expect(repo.current.displayName, 'Furkan');
    });

    test('is a no-op for blank input', () async {
      final before = repo.current.displayName;
      await repo.updateDisplayName('   ');
      expect(repo.current.displayName, before);
    });

    test('is a no-op when the name is unchanged', () async {
      final emissions = <String>[];
      final sub = repo.watch().listen((p) => emissions.add(p.displayName));
      await Future<void>.delayed(Duration.zero);

      await repo.updateDisplayName(repo.current.displayName);
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      // Only the initial snapshot — the redundant rename emitted nothing.
      expect(emissions, [repo.current.displayName]);
    });

    test('emits the renamed profile to watchers', () async {
      final names = <String>[];
      final sub = repo.watch().listen((p) => names.add(p.displayName));
      await Future<void>.delayed(Duration.zero);

      await repo.updateDisplayName('Yeni Ad');
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(names.last, 'Yeni Ad');
    });
  });

  group('paywall upgrades', () {
    test('goPro grants the Pro entitlement and unlimited credits', () async {
      final empty = MockProfileRepository(credits: 0);
      addTearDown(empty.dispose);
      expect(empty.current.hasCredits, isFalse);

      await empty.goPro();
      expect(empty.current.isPro, isTrue);
      expect(empty.current.hasCredits, isTrue); // unlimited despite 0 credits
    });

    test('addCredits tops up the balance; non-positive counts are a no-op', () async {
      final empty = MockProfileRepository(credits: 0);
      addTearDown(empty.dispose);

      await empty.addCredits(30);
      expect(empty.current.credits, 30);

      await empty.addCredits(0);
      await empty.addCredits(-5);
      expect(empty.current.credits, 30);
    });
  });

  group('redeemPromoCode (K12.3)', () {
    test('a credit code tops up the balance and reports the reward', () async {
      final empty = MockProfileRepository(credits: 0);
      addTearDown(empty.dispose);

      final reward = await empty.redeemPromoCode('vibe10'); // case-insensitive
      expect(reward.credits, 10);
      expect(reward.isCredits, isTrue);
      expect(empty.current.credits, 10);
    });

    test('a Pro code grants timed Pro with a future expiry', () async {
      final reward = await repo.redeemPromoCode('PRO30');
      expect(reward.proDays, 30);
      expect(reward.isPro, isTrue);
      expect(repo.current.isPro, isTrue);
      expect(
        repo.current.proExpiresAt!.isAfter(DateTime.now()),
        isTrue,
      );
    });

    test('redeeming the same code twice is rejected (perUserOnce)', () async {
      await repo.redeemPromoCode('VIBE10');
      expect(
        () => repo.redeemPromoCode('VIBE10'),
        throwsA(
          isA<PromoException>().having(
            (e) => e.failure,
            'failure',
            PromoFailure.alreadyRedeemed,
          ),
        ),
      );
    });

    test('an expired code is rejected', () {
      expect(
        () => repo.redeemPromoCode('EXPIRED'),
        throwsA(
          isA<PromoException>().having(
            (e) => e.failure,
            'failure',
            PromoFailure.expired,
          ),
        ),
      );
    });

    test('an unknown code is not found; a blank code is invalid', () {
      expect(
        () => repo.redeemPromoCode('NOPE'),
        throwsA(
          isA<PromoException>().having(
            (e) => e.failure,
            'failure',
            PromoFailure.notFound,
          ),
        ),
      );
      expect(
        () => repo.redeemPromoCode('   '),
        throwsA(
          isA<PromoException>().having(
            (e) => e.failure,
            'failure',
            PromoFailure.invalidCode,
          ),
        ),
      );
    });
  });

  test('watch emits the current snapshot then every mutation', () async {
    final credits = <int>[];
    final sub = repo.watch().listen((p) => credits.add(p.credits));

    // Let the generator deliver its first (snapshot) yield and subscribe to
    // the broadcast controller before we start mutating.
    await Future<void>.delayed(Duration.zero);
    repo.spendCredit();
    await Future<void>.delayed(Duration.zero);
    repo.refundCredit();
    await Future<void>.delayed(Duration.zero);
    await sub.cancel();

    const s = Profile.startingCredits;
    expect(credits, [s, s - 1, s]);
  });
}
