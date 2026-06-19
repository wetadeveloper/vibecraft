import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/utils/app_logger.dart';
import '../../domain/entities/shared_track.dart';
import '../../domain/repositories/shared_repository.dart';
import '../models/firestore_mappers.dart';

/// Firestore-backed [SharedRepository] reading public `shared/{shareId}` docs.
///
/// No auth required — the rules allow `read: if true`. A missing doc maps to
/// null so the viewer renders a graceful "not found". (K14.3)
class FirestoreSharedRepository implements SharedRepository {
  FirestoreSharedRepository(this._db);

  final FirebaseFirestore _db;

  @override
  Future<SharedTrack?> fetch(String shareId) async {
    try {
      final snap = await _db.doc('shared/$shareId').get();
      return snap.toSharedTrack();
    } on FirebaseException catch (e) {
      AppLogger.warning('shared', 'fetch failed: ${e.code}');
      return null;
    }
  }
}
