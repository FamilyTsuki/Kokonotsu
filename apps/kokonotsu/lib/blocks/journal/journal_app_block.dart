import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_journal_block/kokonotsu_journal_block.dart';
import 'package:material_ui/material_ui.dart';

import '../app_block.dart';
import 'journal_block_view.dart';

/// Bloc journal dans l'app.
class JournalAppBlock extends AppBlock {
  const JournalAppBlock();

  @override
  BlockType get type {
    return const JournalBlockType();
  }

  @override
  Widget buildView(Block block, BlockDataSaver onDataChanged) {
    return JournalBlockView(block: block, onDataChanged: onDataChanged);
  }
}
