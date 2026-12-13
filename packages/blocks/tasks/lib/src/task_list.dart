import 'task.dart';

const _tasksKey = 'tasks';

/// Les tâches d'un bloc, dans l'ordre.
class TaskList {
  const TaskList(this.tasks);

  factory TaskList.fromData(Map<String, Object?> data) {
    final rawTasks = data[_tasksKey];
    if (rawTasks is! List) {
      throw const FormatException('Field "$_tasksKey" must be a list.');
    }

    final tasks = <Task>[];
    for (var index = 0; index < rawTasks.length; index++) {
      tasks.add(Task.fromData(rawTasks[index], index));
    }
    return TaskList(tasks);
  }

  final List<Task> tasks;

  int get doneCount {
    var count = 0;
    for (final task in tasks) {
      if (task.done) {
        count += 1;
      }
    }
    return count;
  }

  /// Part des tâches faites, ou `null` s'il n'y a aucune tâche.
  double? get progress {
    if (tasks.isEmpty) {
      return null;
    }
    return doneCount / tasks.length;
  }

  Map<String, Object?> toData() {
    final rawTasks = <Map<String, Object?>>[];
    for (final task in tasks) {
      rawTasks.add(task.toData());
    }
    return {_tasksKey: rawTasks};
  }
}
