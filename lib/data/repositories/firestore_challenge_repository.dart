import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/utils/app_logger.dart';
import '../../domain/entities/challenge.dart';
import '../../domain/repositories/challenge_repository.dart';
import '../models/firestore_mappers.dart';

/// Firestore-backed [ChallengeRepository] reading `challenges/{date}` (K15.2).
///
/// The doc id is the UTC calendar day — the same key `dailyChallenge` writes —
/// so client and server never disagree on which "today" is meant. A missing doc
/// (before the first daily run) maps to null and the Home card hides.
class FirestoreChallengeRepository implements ChallengeRepository {
  FirestoreChallengeRepository(this._db);

  final FirebaseFirestore _db;

  @override
  Future<Challenge?> today() async {
    final date = DateTime.now().toUtc().toIso8601String().substring(0, 10);
    try {
      final snap = await _db.doc('challenges/$date').get();
      return snap.toChallenge();
    } on FirebaseException catch (e) {
      AppLogger.warning('challenge', 'fetch failed: ${e.code}');
      return null;
    }
  }
}
