import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_journal_block/kokonotsu_journal_block.dart';

import 'block_lookup.dart';

/// Premier bloc journal parmi [blocks], ou `null` s'il n'y en a pas.
Block? findJournalBlock(List<Block> blocks) {
  return findBlockOfType(blocks, const JournalBlockType().id);
}
