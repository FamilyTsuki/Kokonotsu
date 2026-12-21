import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_links_block/kokonotsu_links_block.dart';

import 'block_lookup.dart';

/// Premier bloc liens parmi [blocks], ou `null` s'il n'y en a pas.
Block? findLinksBlock(List<Block> blocks) {
  return findBlockOfType(blocks, const LinksBlockType().id);
}
