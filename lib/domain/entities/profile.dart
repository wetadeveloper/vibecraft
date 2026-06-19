import 'package:equatable/equatable.dart';

/// The (anonymous) user's profile. MASTER_PLAN §2: starts with 3 free credits.
class Profile extends Equatable {
  const Profile({
    required this.displayName,
    required this.credits,
    required this.totalCreations,
    bool isPro = false,
    this.proExpiresAt,
  }) : _proActive = isPro;

  final String displayName;
  final int credits;
  final int totalCreations;

  /// Raw server-maintained Pro flag (`profiles/{uid}.isPro`). Set by `goPro`,
  /// extended by `redeemPromoCode`, and cleared by the daily `expireSubscriptions`
  /// cron. Read through the [isPro] getter, never directly.
  final bool _proActive;

  /// When the Pro entitlement lapses. `null` means a non-expiring grant (the
  /// mock `goPro` upgrade); a timestamp means a timed subscription (promo/store).
  final DateTime? proExpiresAt;

  static const int startingCredits = 3;

  /// Pro is active when the flag is set AND not past [proExpiresAt]. The client
  /// treats a lapsed subscription as non-Pro immediately — even before the daily
  /// `expireSubscriptions` cron flips the stored flag server-side.
  bool get isPro =>
      _proActive &&
      (proExpiresAt == null || proExpiresAt!.isAfter(DateTime.now()));

  /// Pro users never run out; otherwise they need at least one credit.
  bool get hasCredits => isPro || credits > 0;

  Profile copyWith({
    String? displayName,
    int? credits,
    int? totalCreations,
    bool? isPro,
    DateTime? proExpiresAt,
  }) {
    return Profile(
      displayName: displayName ?? this.displayName,
      credits: credits ?? this.credits,
      totalCreations: totalCreations ?? this.totalCreations,
      isPro: isPro ?? _proActive,
      proExpiresAt: proExpiresAt ?? this.proExpiresAt,
    );
  }

  @override
  List<Object?> get props => [
    displayName,
    credits,
    totalCreations,
    _proActive,
    proExpiresAt,
  ];
}
