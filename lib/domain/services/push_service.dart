import 'package:equatable/equatable.dart';

/// A push the app received from the backend, parsed from the FCM payload.
/// [generationId] points at the track to open when the user taps the push.
class PushMessage extends Equatable {
  const PushMessage({this.generationId, this.title, this.body});

  final String? generationId;
  final String? title;
  final String? body;

  @override
  List<Object?> get props => [generationId, title, body];
}

/// Notification permission + FCM token registration (MASTER_PLAN K3) and
/// delivery of incoming pushes (K9).
///
/// Permission is requested *just before the first generation* with a rationale,
/// never at launch. The Firebase implementation persists the token via the
/// `setFcmToken` callable and keeps it fresh; the demo path uses a no-op.
abstract interface class PushService {
  /// Whether push is wired for this build (false on the mock/demo backend).
  bool get isAvailable;

  /// Show the OS permission prompt. Returns true when granted (or provisional).
  Future<bool> requestPermission();

  /// Fetch the FCM token, persist it server-side, and listen for refresh.
  Future<void> registerToken();

  /// Pushes that arrive while the app is foregrounded — show an in-app banner
  /// (the OS suppresses the tray notification when the app is open).
  Stream<PushMessage> get onForeground;

  /// Taps that bring the app back from background — navigate to the track.
  Stream<PushMessage> get onOpened;

  /// The push that cold-launched the app from a tap (terminated state), if any.
  Future<PushMessage?> initialMessage();
}
