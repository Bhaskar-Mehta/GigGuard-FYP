import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keeps the JWT in the phone's secure storage (Keystore on Android,
/// Keychain on iOS, encrypted browser storage on web).
class TokenStorage {
  static const _key = 'jwt_token';
  final _storage = const FlutterSecureStorage();

  Future<String?> read() => _storage.read(key: _key);
  Future<void> save(String token) => _storage.write(key: _key, value: token);
  Future<void> clear() => _storage.delete(key: _key);
}
