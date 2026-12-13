import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

import '../projects/loaded_project.dart';
import 'widget_project.dart';

const _tasksBlockType = 'tasks';

/// Résume un projet et ses blocs pour le widget.
WidgetProject summarizeProject(
  Project project,
  List<Block> blocks,
  BlockRegistry registry,
) {
  var tasksDone = 0;
  var tasksTotal = 0;
  for (final block in blocks) {
    if (block.type != _tasksBlockType) {
      continue;
    }
    final taskList = TaskList.fromData(block.data);
    tasksDone += taskList.doneCount;
    tasksTotal += taskList.tasks.length;
  }

  return WidgetProject(
    id: project.id,
    name: project.name,
    progress: computeProjectProgress(blocks, registry),
    tasksDone: tasksDone,
    tasksTotal: tasksTotal,
  );
}

/// Résume tous les projets chargés pour le widget.
List<WidgetProject> summarizeProjects(
  List<LoadedProject> loadedProjects,
  BlockRegistry registry,
) {
  final widgetProjects = <WidgetProject>[];
  for (final loaded in loadedProjects) {
    widgetProjects.add(
      summarizeProject(loaded.project, loaded.blocks, registry),
    );
  }
  return widgetProjects;
}
