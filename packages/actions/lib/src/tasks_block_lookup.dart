import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

import 'action_exception.dart';
import 'block_lookup.dart';

/// Premier bloc tâches parmi [blocks], ou `null` s'il n'y en a pas.
Block? findTasksBlock(List<Block> blocks) {
  return findBlockOfType(blocks, const TasksBlockType().id);
}

/// Premier bloc tâches de [project], ou une erreur s'il n'en a pas.
Block requireTasksBlock(List<Block> blocks, Project project) {
  final block = findTasksBlock(blocks);
  if (block == null) {
    throw ActionException('Le projet « ${project.name} » n\'a pas de tâches.');
  }
  return block;
}

/// Tâches du premier bloc tâches parmi [blocks], ou une liste vide.
List<Task> readTasks(List<Block> blocks) {
  final block = findTasksBlock(blocks);
  if (block == null) {
    return [];
  }
  return TaskList.fromData(block.data).tasks;
}
