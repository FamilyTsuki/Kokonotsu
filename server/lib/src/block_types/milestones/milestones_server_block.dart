import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_milestones_block/kokonotsu_milestones_block.dart';
import 'package:shelf_router/shelf_router.dart';

import '../../progress/project_blocks.dart';
import '../server_block.dart';
import 'milestone_routes.dart';

/// Bloc étapes côté serveur.
class MilestonesServerBlock extends ServerBlock {
  const MilestonesServerBlock();

  @override
  BlockType get type {
    return const MilestonesBlockType();
  }

  @override
  void registerRoutes(Router router, ProjectBlocks projectBlocks) {
    MilestoneRoutes(projectBlocks).register(router);
  }
}
