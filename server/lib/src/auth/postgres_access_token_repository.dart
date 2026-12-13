import 'package:postgres/postgres.dart';

import 'access_token.dart';
import 'access_token_repository.dart';

const _idColumn = 'id';
const _kindColumn = 'kind';
const _nameColumn = 'name';
const _secretHashColumn = 'secret_hash';
const _createdAtColumn = 'created_at';
const _revokedAtColumn = 'revoked_at';

const _selectColumns =
    'SELECT id, kind, name, secret_hash, created_at, revoked_at FROM access_tokens';
const _selectTokenById = '$_selectColumns WHERE id = @id';
const _selectActiveTokenBySecretHash =
    '$_selectColumns WHERE secret_hash = @secret_hash AND revoked_at IS NULL';
const _selectActiveTokensByKind =
    '$_selectColumns WHERE kind = @kind AND revoked_at IS NULL ORDER BY created_at';
const _upsertToken = '''
  INSERT INTO access_tokens (id, kind, name, secret_hash, created_at, revoked_at)
  VALUES (@id, @kind, @name, @secret_hash, @created_at, @revoked_at)
  ON CONFLICT (id) DO UPDATE SET revoked_at = EXCLUDED.revoked_at
''';

/// Stockage des tokens d'accès dans PostgreSQL.
class PostgresAccessTokenRepository implements AccessTokenRepository {
  PostgresAccessTokenRepository(this._pool);

  final Pool<void> _pool;

  @override
  Future<void> saveToken(AccessToken token) async {
    await _pool.execute(
      Sql.named(_upsertToken),
      parameters: {
        _idColumn: token.id,
        _kindColumn: token.kind.name,
        _nameColumn: token.name,
        _secretHashColumn: token.secretHash,
        _createdAtColumn: TypedValue(Type.timestampTz, token.createdAt),
        _revokedAtColumn: TypedValue(Type.timestampTz, token.revokedAt),
      },
    );
  }

  @override
  Future<AccessToken?> findToken(String id) async {
    final result = await _pool.execute(
      Sql.named(_selectTokenById),
      parameters: {_idColumn: id},
    );
    return _firstTokenOrNull(result);
  }

  @override
  Future<AccessToken?> findActiveTokenBySecretHash(String secretHash) async {
    final result = await _pool.execute(
      Sql.named(_selectActiveTokenBySecretHash),
      parameters: {_secretHashColumn: secretHash},
    );
    return _firstTokenOrNull(result);
  }

  @override
  Future<List<AccessToken>> listActiveTokens(AccessTokenKind kind) async {
    final result = await _pool.execute(
      Sql.named(_selectActiveTokensByKind),
      parameters: {_kindColumn: kind.name},
    );
    final tokens = <AccessToken>[];
    for (final row in result) {
      tokens.add(_tokenFromRow(row));
    }
    return tokens;
  }

  AccessToken? _firstTokenOrNull(Result result) {
    if (result.isEmpty) {
      return null;
    }
    return _tokenFromRow(result.first);
  }

  AccessToken _tokenFromRow(ResultRow row) {
    final columns = row.toColumnMap();
    return AccessToken(
      id: columns[_idColumn] as String,
      kind: AccessTokenKind.values.byName(columns[_kindColumn] as String),
      name: columns[_nameColumn] as String,
      secretHash: columns[_secretHashColumn] as String,
      createdAt: columns[_createdAtColumn] as DateTime,
      revokedAt: columns[_revokedAtColumn] as DateTime?,
    );
  }
}
