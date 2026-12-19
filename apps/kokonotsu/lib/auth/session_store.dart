/// Ce que la session garde entre deux lancements : le token et l'adresse du
/// serveur.
abstract class SessionStore {
  Future<String?> readToken();

  Future<void> saveToken(String token);

  Future<void> deleteToken();

  Future<String?> readServerAddress();

  Future<void> saveServerAddress(String address);
}
