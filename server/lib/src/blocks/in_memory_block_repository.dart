import 'package:kokonotsu_core/kokonotsu_core.dart';

import '../sync/changes.dart';
import '../sync/in_memory_changes.dart';
import 'block_repository.dart';

/// Stockage des blocs en mémoire, pour les tests.
class InMemoryBlockRepository implements BlockRepository {
  InMemoryBlockRepository({ChangeCounter? changeCounter})
    : _changes = InMemoryChanges(changeCounter ?? ChangeCounter());

  final Map<String, Block> _blocksById = {};
  final InMemoryChanges _changes;

  @override
  Future<Block?> findBlock(String id) async {
    return _blocksById[id];
  }

  @override
  Future<List<Block>> listActiveBlocks(String projectId) async {
    final blocks = <Block>[];
    for (final block in _blocksById.values) {
      if (block.isDeleted) {
        continue;
      }
      if (block.projectId == projectId) {
        blocks.add(block);
      }
    }
    blocks.sort(_compareByPosition);
    return blocks;
  }

  @override
  Future<void> saveBlock(Block block) async {
    _blocksById[block.id] = block;
    _changes.recordChange(block.id);
  }

  @override
  Future<Changes<Block>> listBlocksChangedSince(int changeNumber) async {
    final blocks = <Block>[];
    for (final id in _changes.idsChangedSince(changeNumber)) {
      blocks.add(_blocksById[id]!);
    }
    return Changes(blocks, _changes.lastNumberSince(changeNumber));
  }
}

int _compareByPosition(Block first, Block second) {
  return first.position.compareTo(second.position);
}
