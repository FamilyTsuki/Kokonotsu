import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

import 'test_database.dart';

final createdAt = DateTime.utc(2026, 12, 1, 10);
final revokedAt = DateTime.utc(2026, 12, 2, 18, 30);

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
  final config = readTestDatabaseConfig();

  group('PostgresAccessTokenRepository', () {
    late Pool<void> pool;
    late PostgresAccessTokenRepository repository;

    setUp(() async {
      pool = openDatabasePool(config!);
      await runMigrations(pool, migrations);
      await pool.execute('DELETE FROM access_tokens');
      repository = PostgresAccessTokenRepository(pool);
    });

    tearDown(() async {
      await pool.close();
    });

    test('a saved token can be found by its id', () async {
      await repository.saveToken(buildToken('1', AccessTokenKind.api));

      final token = await repository.findToken('1');

      expect(token?.kind, AccessTokenKind.api);
      expect(token?.name, 'token 1');
      expect(token?.secretHash, 'hash-1');
      expect(token?.createdAt, createdAt);
    });

    test('finds an active token by the hash of its secret', () async {
      await repository.saveToken(buildToken('1', AccessTokenKind.session));

      final token = await repository.findActiveTokenBySecretHash('hash-1');

      expect(token?.id, '1');
    });

    test('a revoked token is no longer active', () async {
      final token = buildToken('1', AccessTokenKind.api);
      await repository.saveToken(token);

      await repository.saveToken(token.revoke(revokedAt));

      expect(await repository.findActiveTokenBySecretHash('hash-1'), isNull);
      expect((await repository.findToken('1'))?.revokedAt, revokedAt);
    });

    test('lists only active tokens of the requested kind', () async {
      await repository.saveToken(buildToken('1', AccessTokenKind.api));
      await repository.saveToken(buildToken('2', AccessTokenKind.session));
      await repository.saveToken(
        buildToken('3', AccessTokenKind.api).revoke(revokedAt),
      );

      final tokens = await repository.listActiveTokens(AccessTokenKind.api);

      expect(tokens, hasLength(1));
      expect(tokens.first.id, '1');
    });
  }, skip: databaseSkipReason(config));
}
