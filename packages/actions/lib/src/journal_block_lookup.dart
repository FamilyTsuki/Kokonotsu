import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_journal_block/kokonotsu_journal_block.dart';

import 'block_lookup.dart';

/// Premier bloc journal parmi [blocks], ou `null` s'il n'y en a pas.
Block? findJournalBlock(List<Block> blocks) {
  return findBlockOfType(blocks, const JournalBlockType().id);
}

/// Notes du premier bloc journal parmi [blocks], de la plus récente à la plus
/// ancienne, ou une liste vide.
List<JournalEntry> readJournal(List<Block> blocks) {
  final block = findJournalBlock(blocks);
  if (block == null) {
    return [];
  }
  return Journal.fromData(block.data).newestFirst;
}
