import 'access_token.dart';
import 'access_token_repository.dart';

/// Stockage des tokens en mémoire, pour les tests.
class InMemoryAccessTokenRepository implements AccessTokenRepository {
  final Map<String, AccessToken> _tokensById = {};

  @override
  Future<void> saveToken(AccessToken token) async {
    _tokensById[token.id] = token;
  }

  @override
  Future<AccessToken?> findToken(String id) async {
    return _tokensById[id];
  }

  @override
  Future<AccessToken?> findActiveTokenBySecretHash(String secretHash) async {
    for (final token in _tokensById.values) {
      if (token.isRevoked) {
        continue;
      }
      if (token.secretHash == secretHash) {
        return token;
      }
    }
    return null;
  }

  @override
  Future<List<AccessToken>> listActiveTokens(AccessTokenKind kind) async {
    final tokens = <AccessToken>[];
    for (final token in _tokensById.values) {
      if (token.isRevoked) {
        continue;
      }
      if (token.kind == kind) {
        tokens.add(token);
      }
    }
    return tokens;
  }
}
