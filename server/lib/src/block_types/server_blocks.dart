import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:shelf_router/shelf_router.dart';

import '../progress/project_blocks.dart';
import 'journal/journal_server_block.dart';
import 'links/links_server_block.dart';
import 'milestones/milestones_server_block.dart';
import 'server_block.dart';
import 'tasks/tasks_server_block.dart';

/// Blocs connus du serveur. Un nouveau type de bloc s'ajoute ici.
const serverBlocks = <ServerBlock>[
  TasksServerBlock(),
  MilestonesServerBlock(),
  JournalServerBlock(),
  LinksServerBlock(),
];

/// Registre qui connaît le type de chacun des [blocks].
BlockRegistry buildServerBlockRegistry(List<ServerBlock> blocks) {
  final registry = BlockRegistry();
  for (final block in blocks) {
    registry.register(block.type);
  }
  return registry;
}

/// Ajoute au [router] les routes de chacun des [blocks].
void registerServerBlockRoutes(
  Router router,
  ProjectBlocks projectBlocks,
  List<ServerBlock> blocks,
) {
  for (final block in blocks) {
    block.registerRoutes(router, projectBlocks);
  }
}
