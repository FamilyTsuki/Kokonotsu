import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'task_tally.dart';

/// Un projet et son avancement calculé à partir de ses blocs.
class ProjectOverview {
  const ProjectOverview({
    required this.project,
    required this.progress,
    this.tasks = const TaskTally(done: 0, total: 0),
  });

  final Project project;
  final double? progress;

  /// Tâches faites et tâches en tout.
  final TaskTally tasks;
}
