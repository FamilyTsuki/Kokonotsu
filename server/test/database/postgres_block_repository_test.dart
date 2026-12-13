import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

import '../blocks/build_block.dart';
import 'test_database.dart';

Future<void> saveProject(Pool<void> pool, String id) async {
  final createdAt = DateTime.utc(2026, 12, 1);
  await PostgresProjectRepository(pool).saveProject(
    Project(id: id, name: id, createdAt: createdAt, updatedAt: createdAt),
  );
}

void main() {
  final config = readTestDatabaseConfig();

  group('PostgresBlockRepository', () {
    late Pool<void> pool;
    late PostgresBlockRepository repository;

    setUp(() async {
      pool = openDatabasePool(config!);
      await runMigrations(pool, migrations);
      await pool.execute('DELETE FROM blocks');
      await pool.execute('DELETE FROM projects');
      await saveProject(pool, 'project-1');
      await saveProject(pool, 'project-2');
      repository = PostgresBlockRepository(pool);
    });

    tearDown(() async {
      await pool.close();
    });

    test('a saved block keeps all its fields', () async {
      await repository.saveBlock(buildBlock('block-1', 'project-1', 2));

      final block = await repository.findBlock('block-1');

      expect(block?.projectId, 'project-1');
      expect(block?.type, 'tasks');
      expect(block?.position, 2);
      expect(block?.schemaVersion, 1);
      expect(block?.data, {'done': 2});
      expect(block?.updatedAt, blockUpdatedAt);
    });

    test('keeps the date of each field', () async {
      final block = buildBlock('block-1', 'project-1', 0);
      final movedAt = DateTime.utc(2026, 12, 5);
      await repository.saveBlock(block.withPosition(1, movedAt));

      final saved = await repository.findBlock('block-1');

      expect(saved?.positionUpdatedAt, movedAt);
      expect(saved?.dataUpdatedAt, blockUpdatedAt);
    });

    test('lists the blocks changed after a number', () async {
      await repository.saveBlock(buildBlock('block-1', 'project-1', 0));
      final before = await repository.listBlocksChangedSince(0);
      await repository.saveBlock(
        buildBlock('block-1', 'project-1', 0).delete(blockUpdatedAt),
      );

      final changes = await repository.listBlocksChangedSince(
        before.lastChangeNumber,
      );

      expect(changes.items.single.isDeleted, isTrue);
    });

    test('saving a block again replaces its data', () async {
      final block = buildBlock('block-1', 'project-1', 0);
      await repository.saveBlock(block);

      await repository.saveBlock(block.withData({'done': 9}, blockUpdatedAt));

      expect((await repository.findBlock('block-1'))?.data, {'done': 9});
    });

    test('lists the active blocks of a project by position', () async {
      await repository.saveBlock(buildBlock('block-2', 'project-1', 1));
      await repository.saveBlock(buildBlock('block-1', 'project-1', 0));
      await repository.saveBlock(buildBlock('other', 'project-2', 0));
      await repository.saveBlock(
        buildBlock('deleted', 'project-1', 2).delete(blockUpdatedAt),
      );

      final blocks = await repository.listActiveBlocks('project-1');

      final ids = <String>[];
      for (final block in blocks) {
        ids.add(block.id);
      }
      expect(ids, ['block-1', 'block-2']);
    });
  }, skip: databaseSkipReason(config));
}
