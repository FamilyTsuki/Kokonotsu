import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'token_store.dart';

const _tokenKey = 'kokonotsu_session_token';

/// Garde le token dans le trousseau sécurisé du système.
class SecureTokenStore implements TokenStore {
  const SecureTokenStore(this._storage);

  final FlutterSecureStorage _storage;

  @override
  Future<String?> readToken() {
    return _storage.read(key: _tokenKey);
  }

  @override
  Future<void> saveToken(String token) {
    return _storage.write(key: _tokenKey, value: token);
  }

  @override
  Future<void> deleteToken() {
    return _storage.delete(key: _tokenKey);
  }
}
