import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/utils/app_logger.dart';
import '../../domain/entities/generation.dart';
import '../../domain/entities/mood.dart';
import '../../domain/repositories/generation_repository.dart';
import '../../domain/services/prompt_validator.dart';
import '../models/firestore_mappers.dart';

/// Firestore + Functions [GenerationRepository].
///
/// Reads the user's `generations` collection live; starts jobs through the
/// `startGeneration` callable (all writes are server-side per `firestore.rules`).
/// Drop-in replacement for [MockGenerationRepository].
class FirestoreGenerationRepository implements GenerationRepository {
  FirestoreGenerationRepository(this._db, this._functions, this._auth);

  final FirebaseFirestore _db;
  final FirebaseFunctions _functions;
  final FirebaseAuth _auth;

  List<Generation> _current = const [];

  @override
  List<Generation> get current => _current;

  @override
  Stream<List<Generation>> watchAll() async* {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      yield _current;
      return;
    }
    yield _current;
    yield* _db
        .collection('generations')
        .where('uid', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) {
          _current = snap.docs.map((d) => d.toGeneration()).toList();
          return _current;
        });
  }

  @override
  Future<Generation> startGeneration({
    required String prompt,
    required Mood mood,
  }) async {
    // Fail fast on obviously-bad input (server re-validates authoritatively).
    if (!PromptValidator.isValid(prompt)) {
      throw const GenerationException(GenerationFailure.invalidPrompt);
    }

    try {
      final result = await _functions
          .httpsCallable('startGeneration')
          .call<Map<String, dynamic>>({'prompt': prompt.trim(), 'mood': mood.id});

      // The job lands on the stream; return a queued placeholder for callers
      // that want immediate confirmation.
      return Generation(
        id: (result.data['id'] as String?) ?? '',
        prompt: prompt.trim(),
        mood: mood,
        status: GenerationStatus.queued,
        coverSeed: '',
        createdAt: DateTime.now(),
      );
    } on FirebaseFunctionsException catch (e) {
      throw GenerationException(_mapError(e));
    }
  }

  @override
  Future<bool> toggleFavorite(String id) async {
    try {
      final res = await _functions
          .httpsCallable('toggleFavorite')
          .call<Map<String, dynamic>>({'id': id});
      // The live `generations` snapshot reflects the new flag too; the return
      // value lets callers react immediately.
      return (res.data['favorite'] as bool?) ?? false;
    } on FirebaseFunctionsException catch (e) {
      AppLogger.warning('generation', 'toggleFavorite failed: ${e.code}');
      rethrow;
    }
  }

  @override
  Future<String> shareGeneration(String id) async {
    try {
      final res = await _functions
          .httpsCallable('shareGeneration')
          .call<Map<String, dynamic>>({'id': id});
      return (res.data['url'] as String?) ?? '';
    } on FirebaseFunctionsException catch (e) {
      AppLogger.warning('generation', 'shareGeneration failed: ${e.code}');
      rethrow;
    }
  }

  GenerationFailure _mapError(FirebaseFunctionsException e) {
    // Surface the real cause — invalidPrompt is the fallback bucket, so an auth
    // or infra error would otherwise masquerade as "write a few more words".
    AppLogger.warning(
      'generation',
      'startGeneration failed: code=${e.code} message=${e.message}',
    );
    return switch (e.code) {
      'resource-exhausted' => GenerationFailure.noCredits,
      _ => GenerationFailure.invalidPrompt,
    };
  }
}
