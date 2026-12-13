import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'block_repository.dart';

/// Stockage des blocs en mémoire, pour les tests.
class InMemoryBlockRepository implements BlockRepository {
  final Map<String, Block> _blocksById = {};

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
  }
}

int _compareByPosition(Block first, Block second) {
  return first.position.compareTo(second.position);
}
