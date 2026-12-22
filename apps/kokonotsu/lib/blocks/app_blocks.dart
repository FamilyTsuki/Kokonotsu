import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'app_block.dart';
import 'journal/journal_app_block.dart';
import 'links/links_app_block.dart';
import 'milestones/milestones_app_block.dart';
import 'tasks/tasks_app_block.dart';

/// Blocs connus de l'app. Un nouveau type de bloc s'ajoute ici.
const appBlocks = <AppBlock>[
  TasksAppBlock(),
  MilestonesAppBlock(),
  JournalAppBlock(),
  LinksAppBlock(),
];

/// Registre qui connaît le type de chacun des [blocks].
BlockRegistry buildAppBlockRegistry(List<AppBlock> blocks) {
  final registry = BlockRegistry();
  for (final block in blocks) {
    registry.register(block.type);
  }
  return registry;
}

/// Bloc de [blocks] dont le type est [typeId], ou `null` si aucun.
AppBlock? findAppBlock(List<AppBlock> blocks, String typeId) {
  for (final block in blocks) {
    if (block.type.id == typeId) {
      return block;
    }
  }
  return null;
}
