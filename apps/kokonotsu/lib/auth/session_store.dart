/// Ce que la session garde entre deux lancements.
abstract class SessionStore {
  Future<String?> readToken();

  Future<void> saveToken(String token);

  Future<void> deleteToken();
}
