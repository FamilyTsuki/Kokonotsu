import 'package:kokonotsu_core/kokonotsu_core.dart';

/// Stockage des blocs.
abstract class BlockRepository {
  Future<Block?> findBlock(String id);

  /// Blocs non supprimés d'un projet, triés par position.
  Future<List<Block>> listActiveBlocks(String projectId);

  Future<void> saveBlock(Block block);
}
