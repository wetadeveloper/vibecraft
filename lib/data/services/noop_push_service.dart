import '../../domain/services/push_service.dart';

/// [PushService] for the demo path (no Firebase). Does nothing so the UI flow
/// can call it unconditionally; [isAvailable] is false so callers skip the
/// permission prompt, and the message streams stay empty.
class NoopPushService implements PushService {
  const NoopPushService();

  @override
  bool get isAvailable => false;

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<void> registerToken() async {}

  @override
  Stream<PushMessage> get onForeground => const Stream<PushMessage>.empty();

  @override
  Stream<PushMessage> get onOpened => const Stream<PushMessage>.empty();

  @override
  Future<PushMessage?> initialMessage() async => null;
}
