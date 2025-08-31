import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  
  final FlutterSecureStorage _storage;

  TokenStorage(this._storage);

  // Access token methods
  Future<String?> getAccessToken() async {
    try {
      return await _storage.read(key: _accessTokenKey);
    } catch (e) {
      return null;
    }
  }

  Future<void> setAccessToken(String token) async {
    await _storage.write(key: _accessTokenKey, value: token);
  }

  Future<void> removeAccessToken() async {
    await _storage.delete(key: _accessTokenKey);
  }

  // Refresh token methods
  Future<String?> getRefreshToken() async {
    try {
      return await _storage.read(key: _refreshTokenKey);
    } catch (e) {
      return null;
    }
  }

  Future<void> setRefreshToken(String token) async {
    await _storage.write(key: _refreshTokenKey, value: token);
  }

  Future<void> removeRefreshToken() async {
    await _storage.delete(key: _refreshTokenKey);
  }

  // Combined methods
  Future<void> setTokens(String accessToken, String refreshToken) async {
    await Future.wait([
      setAccessToken(accessToken),
      setRefreshToken(refreshToken),
    ]);
  }

  Future<void> clearTokens() async {
    await Future.wait([
      removeAccessToken(),
      removeRefreshToken(),
    ]);
  }

  Future<bool> hasValidTokens() async {
    final accessToken = await getAccessToken();
    final refreshToken = await getRefreshToken();
    return accessToken != null && refreshToken != null;
  }

  // Check if token is expired (basic check)
  bool isTokenExpired(String token) {
    try {
      // JWT tokens have 3 parts separated by dots
      final parts = token.split('.');
      if (parts.length != 3) return true;

      // Decode the payload (second part)
      final payload = parts[1];
      final normalizedPayload = base64UrlNormalize(payload);
      final payloadMap = Map<String, dynamic>.from(
        Uri.splitQueryString(normalizedPayload)
      );

      // Check expiration time
      final exp = payloadMap['exp'];
      if (exp == null) return true;

      final expTime = DateTime.fromMillisecondsSinceEpoch(int.parse(exp) * 1000);
      return DateTime.now().isAfter(expTime);
    } catch (e) {
      return true; // If we can't parse it, consider it expired
    }
  }

  String base64UrlNormalize(String str) {
    // Add padding if necessary
    switch (str.length % 4) {
      case 2:
        str += '==';
        break;
      case 3:
        str += '=';
        break;
    }
    // Replace URL-safe characters
    return str.replaceAll('-', '+').replaceAll('_', '/');
  }
}

// Provider for TokenStorage
final tokenStorageProvider = Provider<TokenStorage>((ref) {
  const storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );
  
  return TokenStorage(storage);
});
