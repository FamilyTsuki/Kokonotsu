import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

import 'test_database.dart';

const testTable = 'migration_runner_test';
const testVersion = 1001;

const testMigrations = [
  Migration(version: testVersion, sql: 'CREATE TABLE $testTable (id integer)'),
];

Future<void> resetTestMigration(Pool<void> pool) async {
  await runMigrations(pool, []);
  await pool.execute('DROP TABLE IF EXISTS $testTable');
  await pool.execute(
    'DELETE FROM schema_migrations WHERE version = $testVersion',
  );
}

void main() {
  final config = readTestDatabaseConfig();

  group('runMigrations', () {
    late Pool<void> pool;

    setUp(() async {
      pool = openDatabasePool(config!);
      await resetTestMigration(pool);
    });

    tearDown(() async {
      await resetTestMigration(pool);
      await pool.close();
    });

    test('applies a pending migration', () async {
      await runMigrations(pool, testMigrations);

      final result = await pool.execute('SELECT count(*) FROM $testTable');
      expect(result.first.first, 0);
    });

    test('does not apply the same migration twice', () async {
      await runMigrations(pool, testMigrations);

      await runMigrations(pool, testMigrations);

      final result = await pool.execute(
        'SELECT count(*) FROM schema_migrations WHERE version = $testVersion',
      );
      expect(result.first.first, 1);
    });
  }, skip: databaseSkipReason(config));
}
