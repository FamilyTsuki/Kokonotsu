import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

const _percentFactor = 100;

/// Avancement en pourcentage entier, ou `null` si rien n'est mesuré.
int? progressPercent(double? progress) {
  if (progress == null) {
    return null;
  }
  return (progress * _percentFactor).round();
}

Map<String, Object?> projectSummaryJson(ProjectSummary summary) {
  return {
    'id': summary.project.id,
    'name': summary.project.name,
    'progress_percent': progressPercent(summary.progress),
  };
}

Map<String, Object?> projectDetailsJson(ProjectDetails details) {
  final tasks = <Map<String, Object?>>[];
  for (final task in details.tasks) {
    tasks.add(taskJson(task));
  }
  return {
    'id': details.project.id,
    'name': details.project.name,
    'progress_percent': progressPercent(details.progress),
    'tasks': tasks,
  };
}

Map<String, Object?> taskJson(Task task) {
  return {
    'id': task.id,
    'title': task.title,
    'done': task.done,
    'due': _dueText(task),
  };
}

Map<String, Object?> taskChangeJson(TaskChange change) {
  return {'project': change.project.name, 'task': taskJson(change.task)};
}

String? _dueText(Task task) {
  final due = task.due;
  if (due == null) {
    return null;
  }
  return due.toIso();
}
