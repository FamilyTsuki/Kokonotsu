import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:test/test.dart';

import '../blocks/build_block.dart';

Project buildProject(String id) {
  final createdAt = DateTime.utc(2026, 12, 1);
  return Project(id: id, name: id, createdAt: createdAt, updatedAt: createdAt);
}

void main() {
  test('lists projects and blocks changed after a number', () async {
    final counter = ChangeCounter();
    final projects = InMemoryProjectRepository(changeCounter: counter);
    final blocks = InMemoryBlockRepository(changeCounter: counter);
    await projects.saveProject(buildProject('project-1'));
    await blocks.saveBlock(buildBlock('block-1', 'project-1', 0));
    await projects.saveProject(buildProject('project-2'));

    final changedProjects = await projects.listProjectsChangedSince(1);
    final changedBlocks = await blocks.listBlocksChangedSince(1);

    expect(changedProjects.items.single.id, 'project-2');
    expect(changedProjects.lastChangeNumber, 3);
    expect(changedBlocks.items.single.id, 'block-1');
    expect(changedBlocks.lastChangeNumber, 2);
  });

  test('saving again moves an item after the others', () async {
    final projects = InMemoryProjectRepository();
    await projects.saveProject(buildProject('project-1'));
    await projects.saveProject(buildProject('project-2'));
    await projects.saveProject(buildProject('project-1'));

    final changes = await projects.listProjectsChangedSince(0);

    expect(changes.items[0].id, 'project-2');
    expect(changes.items[1].id, 'project-1');
  });

  test('nothing changed keeps the requested number', () async {
    final blocks = InMemoryBlockRepository();

    final changes = await blocks.listBlocksChangedSince(7);

    expect(changes.items, isEmpty);
    expect(changes.lastChangeNumber, 7);
  });
}
