import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

final _tasksBlockType = const TasksBlockType().id;

/// Nombre de tâches faites et de tâches en tout dans un projet.
class TaskTally {
  const TaskTally({required this.done, required this.total});

  /// Compte les tâches de tous les blocs tâches de [blocks].
  factory TaskTally.fromBlocks(List<Block> blocks) {
    var done = 0;
    var total = 0;
    for (final block in blocks) {
      if (block.type != _tasksBlockType) {
        continue;
      }
      final taskList = TaskList.fromData(block.data);
      done += taskList.doneCount;
      total += taskList.tasks.length;
    }
    return TaskTally(done: done, total: total);
  }

  final int done;
  final int total;

  /// Texte affiché sous le nom du projet, par exemple « 5 tâches sur 8 ».
  String get label {
    if (total == 0) {
      return 'Aucune tâche';
    }
    if (done == 1 || done == 0) {
      return '$done tâche sur $total';
    }
    return '$done tâches sur $total';
  }
}
