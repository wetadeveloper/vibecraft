import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

import '../../core/utils/app_logger.dart';
import '../../domain/services/push_service.dart';

/// [PushService] backed by FCM + the `setFcmToken` callable.
class FirebasePushService implements PushService {
  FirebasePushService(this._messaging, this._functions);

  final FirebaseMessaging _messaging;
  final FirebaseFunctions _functions;
  bool _refreshHooked = false;

  @override
  bool get isAvailable => true;

  @override
  Future<bool> requestPermission() async {
    final settings = await _messaging.requestPermission();
    final status = settings.authorizationStatus;
    return status == AuthorizationStatus.authorized ||
        status == AuthorizationStatus.provisional;
  }

  @override
  Future<void> registerToken() async {
    try {
      // iOS: getToken() throws (apns-token-not-set) until the APNS token lands.
      // The Simulator never gets one — push needs a real device — and on a real
      // device it can lag a moment after the permission grant. Wait briefly for
      // it; skip quietly when it never arrives so a missing token can't surface
      // as an unhandled exception in the calling flow (e.g. the first generation).
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        if (await _awaitApnsToken() == null) {
          AppLogger.info(
            'push',
            'APNS token unavailable (Simulator or not ready) — skipping FCM token',
          );
          return;
        }
      }

      final token = await _messaging.getToken();
      if (token != null) await _persist(token);

      // Keep profiles/{uid}.fcmToken in sync when the SDK rotates the token.
      if (!_refreshHooked) {
        _refreshHooked = true;
        _messaging.onTokenRefresh.listen(_persist);
      }
    } catch (e) {
      AppLogger.warning('push', 'registerToken skipped: $e');
    }
  }

  /// Poll for the iOS APNS token for a short window — it can arrive a beat after
  /// the permission grant on a real device. Returns null on the Simulator (where
  /// it never comes) once the window elapses.
  Future<String?> _awaitApnsToken() async {
    for (var i = 0; i < 5; i++) {
      final apns = await _messaging.getAPNSToken();
      if (apns != null) return apns;
      await Future<void>.delayed(const Duration(milliseconds: 600));
    }
    return null;
  }

  @override
  Stream<PushMessage> get onForeground =>
      FirebaseMessaging.onMessage.map(_toMessage);

  @override
  Stream<PushMessage> get onOpened =>
      FirebaseMessaging.onMessageOpenedApp.map(_toMessage);

  @override
  Future<PushMessage?> initialMessage() async {
    final msg = await _messaging.getInitialMessage();
    return msg == null ? null : _toMessage(msg);
  }

  PushMessage _toMessage(RemoteMessage msg) => PushMessage(
        generationId: msg.data['generationId'] as String?,
        title: msg.notification?.title,
        body: msg.notification?.body,
      );

  Future<void> _persist(String token) async {
    try {
      await _functions
          .httpsCallable('setFcmToken')
          .call<Map<String, dynamic>>({'token': token});
    } on FirebaseFunctionsException catch (e) {
      AppLogger.warning('push', 'setFcmToken failed: ${e.code}');
    }
  }
}
