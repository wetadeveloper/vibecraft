import '../entities/profile.dart';
import '../entities/promo_reward.dart';

/// Read/observe the current user's profile.
///
/// The mock implementation keeps it in memory; a future Firestore
/// implementation will back it with `profiles/{uid}` — same contract.
abstract interface class ProfileRepository {
  /// Current snapshot.
  Profile get current;

  /// Live profile updates (credits change as generations succeed/fail).
  Stream<Profile> watch();

  /// Update the user's display name. The mock mutates in memory; the Firestore
  /// implementation routes through the `setDisplayName` callable (all profile
  /// writes are server-side per `firestore.rules`). Blank input is a no-op.
  Future<void> updateDisplayName(String name);

  /// Grant the Pro entitlement (unlimited credits). Mock upgrade — real payment
  /// is out of scope (T3). Routes through the `goPro` callable on Firebase.
  Future<void> goPro();

  /// Add [count] one-off credits to the balance (credit-pack purchase, T3).
  /// Routes through the `addCredits` callable on Firebase. No-op if [count] ≤ 0.
  Future<void> addCredits(int count);

  /// Redeem a promo code for credits or timed Pro (K12.3). Routes through the
  /// `redeemPromoCode` callable; the grant flows back through [watch]. Returns
  /// the [PromoReward] for a success message; throws [PromoException] on a bad,
  /// expired, exhausted, or already-redeemed code.
  Future<PromoReward> redeemPromoCode(String code);
}
