import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

import 'action_exception.dart';

/// Premier bloc tâches parmi [blocks], ou `null` s'il n'y en a pas.
Block? findTasksBlock(List<Block> blocks) {
  final tasksTypeId = const TasksBlockType().id;
  for (final block in blocks) {
    if (block.type == tasksTypeId && !block.isDeleted) {
      return block;
    }
  }
  return null;
}

/// Premier bloc tâches de [project], ou une erreur s'il n'en a pas.
Block requireTasksBlock(List<Block> blocks, Project project) {
  final block = findTasksBlock(blocks);
  if (block == null) {
    throw ActionException('Le projet « ${project.name} » n\'a pas de tâches.');
  }
  return block;
}
