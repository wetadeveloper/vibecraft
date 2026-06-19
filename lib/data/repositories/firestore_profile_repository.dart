import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/utils/app_logger.dart';
import '../../domain/entities/profile.dart';
import '../../domain/entities/promo_reward.dart';
import '../../domain/repositories/profile_repository.dart';
import '../models/firestore_mappers.dart';

/// Firestore-backed [ProfileRepository] reading `profiles/{uid}` live.
///
/// Reads only — every mutation (credits, totalCreations) happens server-side in
/// Functions per `firestore.rules`. Same contract as [MockProfileRepository],
/// so swapping is a DI change (see [Env.useFirebase]).
class FirestoreProfileRepository implements ProfileRepository {
  FirestoreProfileRepository(this._db, this._auth, this._functions);

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;
  final FirebaseFunctions _functions;

  // Optimistic default until the first snapshot arrives (onUserCreate seeds 3).
  Profile _current = const Profile(
    displayName: 'Misafir',
    credits: Profile.startingCredits,
    totalCreations: 0,
    isPro: false,
  );

  @override
  Profile get current => _current;

  @override
  Stream<Profile> watch() async* {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      // No session yet (K3 owns sign-in) — emit the default and wait.
      yield _current;
      return;
    }
    yield _current;
    yield* _db.doc('profiles/$uid').snapshots().map((snap) {
      _current = snap.toProfile();
      return _current;
    });
  }

  @override
  Future<void> updateDisplayName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    try {
      await _functions
          .httpsCallable('setDisplayName')
          .call<Map<String, dynamic>>({'displayName': trimmed});
      // The live `profiles/{uid}` snapshot reflects the new name.
    } on FirebaseFunctionsException catch (e) {
      AppLogger.warning('profile', 'setDisplayName failed: ${e.code}');
      rethrow;
    }
  }

  @override
  Future<void> goPro() async {
    try {
      await _functions.httpsCallable('goPro').call<Map<String, dynamic>>();
      // The live `profiles/{uid}` snapshot reflects isPro.
    } on FirebaseFunctionsException catch (e) {
      AppLogger.warning('profile', 'goPro failed: ${e.code}');
      rethrow;
    }
  }

  @override
  Future<void> addCredits(int count) async {
    if (count <= 0) return;
    try {
      await _functions
          .httpsCallable('addCredits')
          .call<Map<String, dynamic>>({'count': count});
    } on FirebaseFunctionsException catch (e) {
      AppLogger.warning('profile', 'addCredits failed: ${e.code}');
      rethrow;
    }
  }

  @override
  Future<PromoReward> redeemPromoCode(String code) async {
    try {
      final res = await _functions
          .httpsCallable('redeemPromoCode')
          .call<Map<String, dynamic>>({'code': code});
      final data = res.data;
      // The grant lands on profiles/{uid}; the live snapshot reflects it.
      return PromoReward(
        credits: (data['credits'] as num?)?.toInt() ?? 0,
        proDays: (data['proDays'] as num?)?.toInt() ?? 0,
      );
    } on FirebaseFunctionsException catch (e) {
      AppLogger.warning('profile', 'redeemPromoCode failed: ${e.code}/${e.message}');
      throw PromoException(_promoFailureFrom(e));
    }
  }

  /// Map the callable's `HttpsError` onto a [PromoFailure]. The function encodes
  /// the precise reason in `message` (e.g. `code-expired`); `code` is the
  /// gRPC-status fallback.
  PromoFailure _promoFailureFrom(FirebaseFunctionsException e) {
    switch (e.message) {
      case 'invalid-code':
        return PromoFailure.invalidCode;
      case 'code-not-found':
      case 'profile-not-found':
        return PromoFailure.notFound;
      case 'code-expired':
        return PromoFailure.expired;
      case 'code-exhausted':
        return PromoFailure.exhausted;
      case 'code-already-redeemed':
        return PromoFailure.alreadyRedeemed;
    }
    // Fall back on the status code when the detail isn't recognized.
    return switch (e.code) {
      'invalid-argument' => PromoFailure.invalidCode,
      'not-found' => PromoFailure.notFound,
      _ => PromoFailure.unknown,
    };
  }
}
