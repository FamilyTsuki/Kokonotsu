import 'package:postgres/postgres.dart';

import 'migration.dart';

const _createMigrationsTable = '''
  CREATE TABLE IF NOT EXISTS schema_migrations (
    version integer PRIMARY KEY,
    applied_at timestamptz NOT NULL DEFAULT now()
  )
''';
const _selectAppliedVersions = 'SELECT version FROM schema_migrations';
const _insertAppliedVersion =
    'INSERT INTO schema_migrations (version) VALUES (@version)';
const _versionParameter = 'version';

/// Applique les migrations qui ne l'ont pas encore été.
Future<void> runMigrations(Pool<void> pool, List<Migration> migrations) async {
  await pool.execute(_createMigrationsTable);
  final appliedVersions = await _readAppliedVersions(pool);

  for (final migration in migrations) {
    if (appliedVersions.contains(migration.version)) {
      continue;
    }
    await _applyMigration(pool, migration);
  }
}

Future<Set<int>> _readAppliedVersions(Pool<void> pool) async {
  final result = await pool.execute(_selectAppliedVersions);
  final versions = <int>{};
  for (final row in result) {
    versions.add(row.first as int);
  }
  return versions;
}

Future<void> _applyMigration(Pool<void> pool, Migration migration) async {
  await pool.runTx((transaction) async {
    await transaction.execute(migration.sql, queryMode: QueryMode.simple);
    await transaction.execute(
      Sql.named(_insertAppliedVersion),
      parameters: {_versionParameter: migration.version},
    );
  });
}
