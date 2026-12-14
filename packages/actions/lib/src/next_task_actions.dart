import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

import 'project_actions.dart';

/// Les prochaines tâches à faire, tous projets confondus.
extension NextTaskActions on ProjectActions {
  /// Tâches pas encore faites, les plus urgentes d'abord. Avec [limit],
  /// seulement les [limit] premières.
  Future<List<OpenTask>> nextTasks({int? limit}) async {
    final openTasks = <OpenTask>[];
    for (final project in await apiClient.listProjects()) {
      final blocks = await apiClient.listBlocks(project.id);
      openTasks.addAll(openTasksOf(project, blocks));
    }
    final sortedTasks = sortByUrgency(openTasks);
    if (limit == null || sortedTasks.length <= limit) {
      return sortedTasks;
    }
    return sortedTasks.sublist(0, limit);
  }
}
