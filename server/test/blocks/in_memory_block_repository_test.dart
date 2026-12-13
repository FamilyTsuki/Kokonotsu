import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:test/test.dart';

import 'build_block.dart';

void main() {
  test('a saved block can be found by its id', () async {
    final repository = InMemoryBlockRepository();

    await repository.saveBlock(buildBlock('block-1', 'project-1', 0));

    expect((await repository.findBlock('block-1'))?.projectId, 'project-1');
  });

  test('lists the active blocks of a project by position', () async {
    final repository = InMemoryBlockRepository();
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
}
