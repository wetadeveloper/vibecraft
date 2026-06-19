import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/app_logger.dart';
import '../../domain/repositories/auth_repository.dart';

part 'auth_state.dart';

/// Drives the silent anonymous session (MASTER_PLAN K3 — no login screen).
///
/// Created app-wide; signs in on construction. The splash watches this to gate
/// its first route (→ onboarding/home) on a resolved session. Once signed in,
/// it best-effort syncs the device locale into the profile.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._auth) : super(const AuthState.unknown()) {
    ensureSignedIn();
  }

  final AuthRepository _auth;

  /// Idempotent. Emits authenticating → authenticated, or error on failure.
  Future<void> ensureSignedIn() async {
    emit(const AuthState.authenticating());
    try {
      // Always delegate to the repository: it reuses a valid persisted session
      // or, when that session is stale (e.g. an iOS Keychain user from a prior
      // emulator run that prod can't verify), drops it and signs in fresh.
      final uid = await _auth.signInAnonymously();
      AppLogger.info('AuthCubit', 'authenticated: $uid');
      emit(AuthState.authenticated(uid));
      _syncLocale();
    } catch (e, st) {
      AppLogger.error('AuthCubit', 'anonymous sign-in failed', e, st);
      emit(const AuthState.error());
    }
  }

  void _syncLocale() {
    final code = PlatformDispatcher.instance.locale.languageCode;
    final supported = code == 'en' ? 'en' : 'tr';
    unawaited(_auth.syncLocale(supported));
  }
}
