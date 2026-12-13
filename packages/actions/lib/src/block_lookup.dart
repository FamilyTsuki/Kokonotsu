import 'package:kokonotsu_core/kokonotsu_core.dart';

/// Premier bloc de type [typeId] parmi [blocks], ou `null` s'il n'y en a pas.
Block? findBlockOfType(List<Block> blocks, String typeId) {
  for (final block in blocks) {
    if (block.type == typeId && !block.isDeleted) {
      return block;
    }
  }
  return null;
}
