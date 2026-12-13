const _idKey = 'id';
const _nameKey = 'name';
const _progressKey = 'progress';
const _tasksDoneKey = 'tasks_done';
const _tasksTotalKey = 'tasks_total';

/// Résumé d'un projet tel qu'affiché par le widget Android.
class WidgetProject {
  const WidgetProject({
    required this.id,
    required this.name,
    required this.progress,
    required this.tasksDone,
    required this.tasksTotal,
  });

  final String id;
  final String name;
  final double? progress;
  final int tasksDone;
  final int tasksTotal;

  Map<String, Object?> toJson() {
    return {
      _idKey: id,
      _nameKey: name,
      _progressKey: progress,
      _tasksDoneKey: tasksDone,
      _tasksTotalKey: tasksTotal,
    };
  }
}
