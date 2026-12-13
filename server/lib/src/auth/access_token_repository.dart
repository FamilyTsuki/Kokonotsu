import 'access_token.dart';

/// Stockage des tokens d'accès.
abstract class AccessTokenRepository {
  Future<void> saveToken(AccessToken token);

  Future<AccessToken?> findToken(String id);

  /// Token non révoqué dont le secret a ce hash.
  Future<AccessToken?> findActiveTokenBySecretHash(String secretHash);

  /// Tokens non révoqués de ce type.
  Future<List<AccessToken>> listActiveTokens(AccessTokenKind kind);
}
