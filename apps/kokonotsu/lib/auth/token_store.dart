/// Stockage du token de session entre deux lancements.
abstract class TokenStore {
  Future<String?> readToken();

  Future<void> saveToken(String token);

  Future<void> deleteToken();
}
