import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';
import 'package:shelf_router/shelf_router.dart';

import '../../progress/project_blocks.dart';
import '../server_block.dart';
import 'task_routes.dart';

/// Bloc tâches côté serveur.
class TasksServerBlock extends ServerBlock {
  const TasksServerBlock();

  @override
  BlockType get type {
    return const TasksBlockType();
  }

  @override
  void registerRoutes(Router router, ProjectBlocks projectBlocks) {
    TaskRoutes(projectBlocks).register(router);
  }
}
