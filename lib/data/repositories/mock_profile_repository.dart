import 'dart:async';

import '../../domain/entities/profile.dart';
import '../../domain/entities/promo_reward.dart';
import '../../domain/repositories/profile_repository.dart';

/// In-memory [ProfileRepository] for the demo. Credits are mutated by the
/// generation pipeline via [spendCredit] / [refundCredit].
class MockProfileRepository implements ProfileRepository {
  MockProfileRepository({
    int credits = Profile.startingCredits,
    int totalCreations = 0,
  }) : _profile = Profile(
         displayName: 'Misafir',
         credits: credits,
         totalCreations: totalCreations,
       );

  Profile _profile;
  final _controller = StreamController<Profile>.broadcast();

  @override
  Profile get current => _profile;

  @override
  Stream<Profile> watch() async* {
    yield _profile;
    yield* _controller.stream;
  }

  /// Returns false (without mutating) when there are no credits left.
  bool spendCredit() {
    if (!_profile.hasCredits) return false;
    _emit(_profile.copyWith(credits: _profile.credits - 1));
    return true;
  }

  void refundCredit() {
    _emit(_profile.copyWith(credits: _profile.credits + 1));
  }

  void markCreationSucceeded() {
    _emit(_profile.copyWith(totalCreations: _profile.totalCreations + 1));
  }

  @override
  Future<void> updateDisplayName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed == _profile.displayName) return;
    _emit(_profile.copyWith(displayName: trimmed));
  }

  @override
  Future<void> goPro() async {
    if (_profile.isPro) return;
    _emit(_profile.copyWith(isPro: true));
  }

  @override
  Future<void> addCredits(int count) async {
    if (count <= 0) return;
    _emit(_profile.copyWith(credits: _profile.credits + count));
  }

  /// Demo promo codes (the emulator-off path mirrors `redeemPromoCode`):
  /// `VIBE10` → 10 credits, `PRO30` → 30 Pro days, `EXPIRED` → always expired.
  /// Each code is per-user-once, tracked in [_redeemed].
  static const _credits = <String, int>{'VIBE10': 10};
  static const _proDays = <String, int>{'PRO30': 30};
  final Set<String> _redeemed = {};

  @override
  Future<PromoReward> redeemPromoCode(String code) async {
    final c = code.trim().toUpperCase();
    if (c.isEmpty) throw const PromoException(PromoFailure.invalidCode);
    if (c == 'EXPIRED') throw const PromoException(PromoFailure.expired);
    if (_redeemed.contains(c)) {
      throw const PromoException(PromoFailure.alreadyRedeemed);
    }

    if (_credits.containsKey(c)) {
      final n = _credits[c]!;
      _redeemed.add(c);
      _emit(_profile.copyWith(credits: _profile.credits + n));
      return PromoReward(credits: n);
    }
    if (_proDays.containsKey(c)) {
      final days = _proDays[c]!;
      _redeemed.add(c);
      final now = DateTime.now();
      final base = (_profile.proExpiresAt?.isAfter(now) ?? false)
          ? _profile.proExpiresAt!
          : now;
      _emit(_profile.copyWith(
        isPro: true,
        proExpiresAt: base.add(Duration(days: days)),
      ));
      return PromoReward(proDays: days);
    }

    throw const PromoException(PromoFailure.notFound);
  }

  void _emit(Profile next) {
    _profile = next;
    _controller.add(next);
  }

  void dispose() => _controller.close();
}
