import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_milestones_block/kokonotsu_milestones_block.dart';
import 'package:material_ui/material_ui.dart';

import '../app_block.dart';
import 'milestones_block_view.dart';

/// Bloc étapes dans l'app.
class MilestonesAppBlock extends AppBlock {
  const MilestonesAppBlock();

  @override
  BlockType get type {
    return const MilestonesBlockType();
  }

  @override
  Widget buildView(Block block, BlockDataSaver onDataChanged) {
    return MilestonesBlockView(block: block, onDataChanged: onDataChanged);
  }
}
