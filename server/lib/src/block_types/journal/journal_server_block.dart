import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_journal_block/kokonotsu_journal_block.dart';
import 'package:shelf_router/shelf_router.dart';

import '../../progress/project_blocks.dart';
import '../server_block.dart';
import 'journal_routes.dart';

/// Bloc journal côté serveur.
class JournalServerBlock extends ServerBlock {
  const JournalServerBlock();

  @override
  BlockType get type {
    return const JournalBlockType();
  }

  @override
  void registerRoutes(Router router, ProjectBlocks projectBlocks) {
    JournalRoutes(projectBlocks).register(router);
  }
}
