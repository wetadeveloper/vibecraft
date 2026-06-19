import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Manages JWT access & refresh tokens via encrypted secure storage.
/// Singleton — obtain the instance with [getInstance].
class TokenManager {
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';

  static TokenManager? _instance;
  static FlutterSecureStorage? _storage;

  TokenManager._();

  static Future<TokenManager> getInstance() async {
    if (_instance == null) {
      _instance = TokenManager._();
      _storage = const FlutterSecureStorage(
        aOptions: AndroidOptions(encryptedSharedPreferences: true),
        iOptions: IOSOptions(
          accessibility: KeychainAccessibility.first_unlock,
        ),
      );
    }
    return _instance!;
  }

  // --- Access Token ---
  Future<void> saveAccessToken(String token) async =>
      _storage?.write(key: _accessTokenKey, value: token);

  Future<String?> getAccessToken() async =>
      _storage?.read(key: _accessTokenKey);

  Future<void> removeAccessToken() async =>
      _storage?.delete(key: _accessTokenKey);

  // --- Refresh Token ---
  Future<void> saveRefreshToken(String token) async =>
      _storage?.write(key: _refreshTokenKey, value: token);

  Future<String?> getRefreshToken() async =>
      _storage?.read(key: _refreshTokenKey);

  Future<void> removeRefreshToken() async =>
      _storage?.delete(key: _refreshTokenKey);

  // --- Convenience ---
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await saveAccessToken(accessToken);
    await saveRefreshToken(refreshToken);
  }

  Future<void> clearTokens() async {
    await removeAccessToken();
    await removeRefreshToken();
  }

  Future<bool> hasAccessToken() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  Future<String?> getBearerToken() async {
    final token = await getAccessToken();
    return token != null ? 'Bearer $token' : null;
  }
}
