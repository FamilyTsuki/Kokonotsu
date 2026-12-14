import 'package:kokonotsu_core/kokonotsu_core.dart';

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

  /// Nouvelle liste avec une tâche ajoutée à la fin.
  TaskList withNewTask(String title, {DueDate? due}) {
    final newTask = Task(
      id: '${_highestNumericId() + 1}',
      title: title,
      done: false,
      due: due,
    );
    return TaskList([...tasks, newTask]);
  }

  /// Nouvelle liste où la tâche [taskId] change d'état.
  TaskList withTaskToggled(String taskId) {
    final updatedTasks = <Task>[];
    for (final task in tasks) {
      if (task.id == taskId) {
        updatedTasks.add(task.withDone(!task.done));
      } else {
        updatedTasks.add(task);
      }
    }
    return TaskList(updatedTasks);
  }

  /// La tâche [taskId], ou `null` si elle n'existe pas.
  Task? findTask(String taskId) {
    for (final task in tasks) {
      if (task.id == taskId) {
        return task;
      }
    }
    return null;
  }

  /// Nouvelle liste où la tâche [taskId] est faite ou non selon [done].
  TaskList withTaskDone(String taskId, {required bool done}) {
    final updatedTasks = <Task>[];
    for (final task in tasks) {
      if (task.id == taskId) {
        updatedTasks.add(task.withDone(done));
      } else {
        updatedTasks.add(task);
      }
    }
    return TaskList(updatedTasks);
  }

  /// Nouvelle liste où la tâche [taskId] a l'échéance [due] (ou aucune).
  TaskList withTaskDue(String taskId, DueDate? due) {
    final updatedTasks = <Task>[];
    for (final task in tasks) {
      if (task.id == taskId) {
        updatedTasks.add(task.withDue(due));
      } else {
        updatedTasks.add(task);
      }
    }
    return TaskList(updatedTasks);
  }

  /// Nouvelle liste où la tâche [taskId] a le titre [title].
  TaskList withTaskTitle(String taskId, String title) {
    final updatedTasks = <Task>[];
    for (final task in tasks) {
      if (task.id == taskId) {
        updatedTasks.add(task.withTitle(title));
      } else {
        updatedTasks.add(task);
      }
    }
    return TaskList(updatedTasks);
  }

  /// Nouvelle liste sans la tâche [taskId].
  TaskList withoutTask(String taskId) {
    final remainingTasks = <Task>[];
    for (final task in tasks) {
      if (task.id != taskId) {
        remainingTasks.add(task);
      }
    }
    return TaskList(remainingTasks);
  }

  int _highestNumericId() {
    var highestId = 0;
    for (final task in tasks) {
      final numericId = int.tryParse(task.id);
      if (numericId != null && numericId > highestId) {
        highestId = numericId;
      }
    }
    return highestId;
  }

  Map<String, Object?> toData() {
    final rawTasks = <Map<String, Object?>>[];
    for (final task in tasks) {
      rawTasks.add(task.toData());
    }
    return {_tasksKey: rawTasks};
  }
}
