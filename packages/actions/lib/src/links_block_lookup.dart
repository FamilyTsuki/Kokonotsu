import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_links_block/kokonotsu_links_block.dart';

import 'block_lookup.dart';

/// Premier bloc liens parmi [blocks], ou `null` s'il n'y en a pas.
Block? findLinksBlock(List<Block> blocks) {
  return findBlockOfType(blocks, const LinksBlockType().id);
}

/// Liens du premier bloc liens parmi [blocks], ou une liste vide.
List<Link> readLinks(List<Block> blocks) {
  final block = findLinksBlock(blocks);
  if (block == null) {
    return [];
  }
  return LinkList.fromData(block.data).links;
}
