import 'package:equatable/equatable.dart';

/// What a redeemed promo code grants — either one-off [credits] or [proDays] of
/// timed Pro (exactly one is non-zero). Returned by
/// [ProfileRepository.redeemPromoCode] so the UI can show a precise message.
class PromoReward extends Equatable {
  const PromoReward({this.credits = 0, this.proDays = 0});

  final int credits;
  final int proDays;

  bool get isPro => proDays > 0;
  bool get isCredits => credits > 0;

  @override
  List<Object?> get props => [credits, proDays];
}

/// Why a promo redemption failed. Maps the server's HttpsError detail (or the
/// mock's reason) onto a localizable case so the presentation layer stays
/// Firebase-agnostic.
enum PromoFailure {
  /// Empty/malformed code (client-side or `invalid-argument`).
  invalidCode,

  /// No such code / profile (`not-found`).
  notFound,

  /// Code's `expiresAt` has passed.
  expired,

  /// Code's `maxUses` cap is reached.
  exhausted,

  /// This user already redeemed a `perUserOnce` code.
  alreadyRedeemed,

  /// Network/unexpected/misconfigured — generic fallback.
  unknown,
}

/// Thrown by [ProfileRepository.redeemPromoCode] on failure.
class PromoException implements Exception {
  const PromoException(this.failure);
  final PromoFailure failure;

  @override
  String toString() => 'PromoException($failure)';
}
