import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'session_store.dart';

const _tokenKey = 'kokonotsu_session_token';

/// Garde la session dans le trousseau sécurisé du système.
class SecureSessionStore implements SessionStore {
  const SecureSessionStore(this._storage);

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
