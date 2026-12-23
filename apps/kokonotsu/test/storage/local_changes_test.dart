import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/storage/local_changes.dart';
import 'package:kokonotsu/storage/local_store.dart';

import '../support/test_app.dart';
import '../support/test_store.dart';

final changedAt = DateTime.utc(2026, 12, 14, 9);

LocalChanges buildChanges(LocalStore store) {
  var nextId = 0;
  String generateId() {
    nextId += 1;
    return 'id-$nextId';
  }

  DateTime now() {
    return changedAt;
  }

  return LocalChanges(
    store: store,
    registry: buildRegistry(),
    generateId: generateId,
    now: now,
  );
}

void main() {
  test('a new project is stored and waits to be sent', () async {
    final store = openTestStore();

    final project = await buildChanges(store).createProject(' Kokonotsu ');

    expect(project.name, 'Kokonotsu');
    expect(project.createdAt, changedAt);
    expect((await store.listProjects()).single.id, project.id);
    expect(await store.isProjectPending(project.id), isTrue);
  });

  test('a new block goes after the others with its initial data', () async {
    final store = openTestStore();
    final changes = buildChanges(store);

    await changes.addBlock('project-1', 'tasks');
    final block = await changes.addBlock('project-1', 'milestones');

    expect(block.position, 1);
    expect(block.data, {'milestones': <Object?>[]});
    expect(await store.isBlockPending(block.id), isTrue);
  });

  test('refuses an unknown block type', () async {
    final store = openTestStore();

    await expectLater(
      buildChanges(store).addBlock('project-1', 'kanban'),
      throwsArgumentError,
    );
  });

  test('updating data dates the change', () async {
    final store = openTestStore();
    final changes = buildChanges(store);
    final block = await changes.addBlock('project-1', 'tasks');
    await store.markSent(await store.listPendingChanges());

    final updated = await changes.updateBlockData(block, {
      'tasks': [
        {'id': '1', 'title': 'Synchro', 'done': false},
      ],
    });

    expect(updated.dataUpdatedAt, changedAt);
    expect(await store.isBlockPending(block.id), isTrue);
  });

  test('a removed block is kept as deleted until it is sent', () async {
    final store = openTestStore();
    final changes = buildChanges(store);
    final block = await changes.addBlock('project-1', 'tasks');

    await changes.removeBlock(block);

    expect(await store.listBlocks('project-1'), isEmpty);
    expect((await store.findBlock(block.id))?.isDeleted, isTrue);
    expect(await store.isBlockPending(block.id), isTrue);
  });

  test('finds the first block of a type', () async {
    final store = openTestStore();
    final changes = buildChanges(store);
    await changes.addBlock('project-1', 'journal');
    final tasks = await changes.addBlock('project-1', 'tasks');
    await changes.addBlock('project-1', 'tasks');

    final found = await changes.findOrAddBlock('project-1', 'tasks');

    expect(found.id, tasks.id);
    expect(await store.listBlocks('project-1'), hasLength(3));
  });

  test('adds a block when the project has none of that type', () async {
    final store = openTestStore();
    final changes = buildChanges(store);
    await changes.addBlock('project-1', 'journal');

    final added = await changes.findOrAddBlock('project-1', 'tasks');

    expect(added.type, 'tasks');
    expect(await store.listBlocks('project-1'), hasLength(2));
  });

  test('a renamed project is dated and waits to be sent', () async {
    final store = openTestStore();
    final changes = buildChanges(store);
    final project = await changes.createProject('Kokonotsu');

    final renamed = await changes.renameProject(project, ' Suivi ');

    expect(renamed.name, 'Suivi');
    expect(renamed.nameUpdatedAt, changedAt);
    expect((await store.listProjects()).single.name, 'Suivi');
    expect(await store.isProjectPending(project.id), isTrue);
  });

  test('describing a project saves it as pending', () async {
    final store = openTestStore();
    final changes = buildChanges(store);
    final project = await changes.createProject('Kokonotsu');
    await store.markSent(await store.listPendingChanges());

    final described = await changes.describeProject(project, '  Suivi  ');

    expect(described.description, 'Suivi');
    expect(described.descriptionUpdatedAt, changedAt);
    expect((await store.listProjects()).single.description, 'Suivi');
    expect(await store.isProjectPending(project.id), isTrue);
  });

  test('a deleted project is hidden and waits to be sent', () async {
    final store = openTestStore();
    final changes = buildChanges(store);
    final project = await changes.createProject('Kokonotsu');

    await changes.deleteProject(project);

    expect(await store.listProjects(), isEmpty);
    expect(await store.isProjectPending(project.id), isTrue);
  });
}
