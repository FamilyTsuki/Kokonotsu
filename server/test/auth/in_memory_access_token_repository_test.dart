import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:test/test.dart';

final createdAt = DateTime.utc(2026, 12, 1);

AccessToken buildToken(String id, AccessTokenKind kind) {
  return AccessToken(
    id: id,
    kind: kind,
    name: 'token $id',
    secretHash: 'hash-$id',
    createdAt: createdAt,
  );
}

void main() {
  test('finds an active token by the hash of its secret', () async {
    final repository = InMemoryAccessTokenRepository();
    await repository.saveToken(buildToken('1', AccessTokenKind.api));

    final token = await repository.findActiveTokenBySecretHash('hash-1');

    expect(token?.id, '1');
  });

  test('does not find a revoked token by its hash', () async {
    final repository = InMemoryAccessTokenRepository();
    final token = buildToken('1', AccessTokenKind.api);
    await repository.saveToken(token.revoke(createdAt));

    expect(await repository.findActiveTokenBySecretHash('hash-1'), isNull);
  });

  test('lists only active tokens of the requested kind', () async {
    final repository = InMemoryAccessTokenRepository();
    await repository.saveToken(buildToken('1', AccessTokenKind.api));
    await repository.saveToken(buildToken('2', AccessTokenKind.session));
    await repository.saveToken(
      buildToken('3', AccessTokenKind.api).revoke(createdAt),
    );

    final tokens = await repository.listActiveTokens(AccessTokenKind.api);

    expect(tokens, hasLength(1));
    expect(tokens.first.id, '1');
  });
}
