import 'access_token.dart';
import 'access_token_repository.dart';
import 'token_secret.dart';

/// Token tout juste créé, avec son secret en clair.
class IssuedToken {
  const IssuedToken({required this.token, required this.secret});

  final AccessToken token;
  final String secret;
}

/// Crée et enregistre de nouveaux tokens d'accès.
class TokenIssuer {
  TokenIssuer({
    required this.repository,
    required this.generateId,
    required this.now,
  });

  final AccessTokenRepository repository;
  final String Function() generateId;
  final DateTime Function() now;

  Future<IssuedToken> issue(AccessTokenKind kind, String name) async {
    final secret = generateTokenSecret();
    final token = AccessToken(
      id: generateId(),
      kind: kind,
      name: name,
      secretHash: await hashTokenSecret(secret),
      createdAt: now(),
    );
    await repository.saveToken(token);
    return IssuedToken(token: token, secret: secret);
  }
}
