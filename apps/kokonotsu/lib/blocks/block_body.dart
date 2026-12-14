import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app_block.dart';
import 'app_blocks.dart';

/// Contenu propre au type du bloc, ou `null` si l'app ne sait pas l'afficher.
Widget? buildBlockBody(
  Block block,
  BlockDataSaver onDataChanged, {
  List<AppBlock> blocks = appBlocks,
}) {
  final appBlock = findAppBlock(blocks, block.type);
  if (appBlock == null) {
    return null;
  }
  return appBlock.buildView(block, onDataChanged);
}
