import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

/// Un projet et son avancement.
class ProjectSummary {
  const ProjectSummary({required this.project, required this.progress});

  final Project project;
  final double? progress;
}

/// Un projet, son avancement et ses tâches.
class ProjectDetails {
  const ProjectDetails({
    required this.project,
    required this.progress,
    required this.tasks,
  });

  final Project project;
  final double? progress;
  final List<Task> tasks;
}

/// Une tâche qui vient d'être ajoutée ou modifiée.
class TaskChange {
  const TaskChange({required this.project, required this.task});

  final Project project;
  final Task task;
}
