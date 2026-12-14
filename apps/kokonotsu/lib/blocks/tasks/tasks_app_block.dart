import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';
import 'package:material_ui/material_ui.dart';

import '../app_block.dart';
import 'tasks_block_view.dart';

/// Bloc tâches dans l'app.
class TasksAppBlock extends AppBlock {
  const TasksAppBlock();

  @override
  BlockType get type {
    return const TasksBlockType();
  }

  @override
  Widget buildView(Block block, BlockDataSaver onDataChanged) {
    return TasksBlockView(block: block, onDataChanged: onDataChanged);
  }
}
