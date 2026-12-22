import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'blocks/journal/journal_cli_block.dart';
import 'blocks/links/links_cli_block.dart';
import 'blocks/milestones/milestones_cli_block.dart';
import 'blocks/tasks/tasks_cli_block.dart';
import 'cli_block.dart';

/// Blocs connus de `koko`, dans l'ordre où `koko show` les affiche. Un nouveau
/// type de bloc s'ajoute ici.
const cliBlocks = <CliBlock>[
  TasksCliBlock(),
  MilestonesCliBlock(),
  LinksCliBlock(),
  JournalCliBlock(),
];

/// Registre qui connaît le type de chacun des [blocks].
BlockRegistry buildCliBlockRegistry(List<CliBlock> blocks) {
  final registry = BlockRegistry();
  for (final block in blocks) {
    registry.register(block.type);
  }
  return registry;
}
