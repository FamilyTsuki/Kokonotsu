import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_links_block/kokonotsu_links_block.dart';
import 'package:material_ui/material_ui.dart';

import '../app_block.dart';
import 'links_block_view.dart';

/// Bloc liens dans l'app.
class LinksAppBlock extends AppBlock {
  const LinksAppBlock();

  @override
  BlockType get type {
    return const LinksBlockType();
  }

  @override
  Widget buildView(Block block, BlockDataSaver onDataChanged) {
    return LinksBlockView(block: block, onDataChanged: onDataChanged);
  }
}
