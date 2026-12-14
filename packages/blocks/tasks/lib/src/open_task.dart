import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'task.dart';
import 'task_list.dart';
import 'tasks_block_type.dart';

/// Une tâche pas encore faite, avec le projet et le bloc qui la contiennent.
class OpenTask {
  const OpenTask({
    required this.project,
    required this.block,
    required this.task,
  });

  final Project project;
  final Block block;
  final Task task;
}

/// Tâches pas encore faites des blocs tâches de [project], dans l'ordre des
/// blocs puis des tâches.
List<OpenTask> openTasksOf(Project project, List<Block> blocks) {
  final openTasks = <OpenTask>[];
  for (final block in blocks) {
    if (block.type != const TasksBlockType().id) {
      continue;
    }
    for (final task in TaskList.fromData(block.data).tasks) {
      if (!task.done) {
        openTasks.add(OpenTask(project: project, block: block, task: task));
      }
    }
  }
  return openTasks;
}

/// Les tâches avec une échéance d'abord, la plus proche en premier, puis
/// celles sans échéance. À échéance égale, l'ordre de départ est gardé.
List<OpenTask> sortByUrgency(List<OpenTask> openTasks) {
  final datedTasks = <OpenTask>[];
  final undatedTasks = <OpenTask>[];
  for (final openTask in openTasks) {
    if (openTask.task.due == null) {
      undatedTasks.add(openTask);
    } else {
      datedTasks.add(openTask);
    }
  }
  _sortByDueDate(datedTasks);
  return [...datedTasks, ...undatedTasks];
}

/// Tri par insertion, qui garde l'ordre des tâches de même échéance.
void _sortByDueDate(List<OpenTask> datedTasks) {
  for (var index = 1; index < datedTasks.length; index++) {
    final current = datedTasks[index];
    var position = index;
    while (position > 0 && _comesAfter(datedTasks[position - 1], current)) {
      datedTasks[position] = datedTasks[position - 1];
      position -= 1;
    }
    datedTasks[position] = current;
  }
}

bool _comesAfter(OpenTask first, OpenTask second) {
  return first.task.due!.compareTo(second.task.due!) > 0;
}
