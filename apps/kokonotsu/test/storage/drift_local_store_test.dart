import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/storage/drift_local_store.dart';
import 'package:kokonotsu/storage/local_database.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';

final monday = DateTime.utc(2026, 12, 14);
final tuesday = DateTime.utc(2026, 12, 15);

Project buildProject(String id, DateTime createdAt) {
  return Project(
    id: id,
    name: 'Projet $id',
    createdAt: createdAt,
    updatedAt: createdAt,
  );
}

Block buildBlock(String id, int position) {
  return Block(
    id: id,
    projectId: 'project-1',
    type: 'tasks',
    position: position,
    schemaVersion: 1,
    data: {'tasks': []},
    updatedAt: monday,
  );
}

void main() {
  late LocalDatabase database;
  late DriftLocalStore store;

  setUp(() {
    database = LocalDatabase(NativeDatabase.memory());
    store = DriftLocalStore(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('lists projects by creation date without deleted ones', () async {
    await store.saveProject(buildProject('b', tuesday), pending: false);
    await store.saveProject(buildProject('a', monday), pending: false);
    await store.saveProject(
      buildProject('c', monday).copyDeleted(tuesday),
      pending: false,
    );

    final projects = await store.listProjects();

    expect(projects[0].id, 'a');
    expect(projects[1].id, 'b');
    expect(projects, hasLength(2));
  });

  test('lists the blocks of a project by position', () async {
    await store.saveBlock(buildBlock('block-2', 1), pending: false);
    await store.saveBlock(buildBlock('block-1', 0), pending: false);
    await store.saveBlock(
      buildBlock('block-3', 2).delete(tuesday),
      pending: false,
    );

    final blocks = await store.listBlocks('project-1');

    expect(blocks[0].id, 'block-1');
    expect(blocks[1].id, 'block-2');
    expect(blocks, hasLength(2));
  });

  test('saving again replaces the stored version', () async {
    final block = buildBlock('block-1', 0);
    await store.saveBlock(block, pending: false);

    await store.saveBlock(block.withPosition(4, tuesday), pending: true);

    expect((await store.findBlock('block-1'))?.position, 4);
    expect(await store.isBlockPending('block-1'), isTrue);
  });

  test('lists pending changes then forgets what was sent', () async {
    await store.saveProject(buildProject('a', monday), pending: true);
    await store.saveBlock(buildBlock('block-1', 0), pending: true);
    await store.saveBlock(buildBlock('block-2', 1), pending: false);

    final pending = await store.listPendingChanges();
    await store.markSent(pending);

    expect(pending.projects.single.id, 'a');
    expect(pending.blocks.single.id, 'block-1');
    expect((await store.listPendingChanges()).isEmpty, isTrue);
  });

  test('keeps a change made after it was sent', () async {
    final block = buildBlock('block-1', 0);
    await store.saveBlock(block, pending: true);
    final sent = await store.listPendingChanges();

    await store.saveBlock(block.withPosition(2, tuesday), pending: true);
    await store.markSent(sent);

    expect(await store.isBlockPending('block-1'), isTrue);
  });

  test('remembers the last change number', () async {
    expect(await store.readChangeNumber(), 0);

    await store.saveChangeNumber(12);
    await store.saveChangeNumber(15);

    expect(await store.readChangeNumber(), 15);
  });

  test('remembers the last notification shown', () async {
    expect(await store.readSeenNotificationNumber(), isNull);

    await store.saveSeenNotificationNumber(3);
    await store.saveSeenNotificationNumber(5);

    expect(await store.readSeenNotificationNumber(), 5);
  });
}

extension on Project {
  Project copyDeleted(DateTime deletedAt) {
    return Project(
      id: id,
      name: name,
      createdAt: createdAt,
      updatedAt: deletedAt,
      deletedAt: deletedAt,
    );
  }
}
