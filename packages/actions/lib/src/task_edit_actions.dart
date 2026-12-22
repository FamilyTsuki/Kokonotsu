import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

import 'action_exception.dart';
import 'project_actions.dart';
import 'project_details.dart';
import 'project_lookup.dart';
import 'tasks_block_lookup.dart';

/// Changement du titre et suppression des tâches.
extension TaskEditActions on ProjectActions {
  /// Donne à la tâche [taskId] le titre [newTitle].
  Future<TaskChange> renameTask(
    String projectReference,
    String taskId,
    String newTitle,
  ) async {
    final title = newTitle.trim();
    if (title.isEmpty) {
      throw const ActionException('Le nouveau titre est vide.');
    }
    final found = await _findTask(projectReference, taskId);
    final updatedList = found.taskList.withTaskTitle(taskId, title);
    await apiClient.updateBlockData(found.block.id, updatedList.toData());
    return TaskChange(
      project: found.project,
      task: updatedList.findTask(taskId)!,
    );
  }

  /// Supprime la tâche [taskId] et la renvoie.
  Future<TaskChange> removeTask(String projectReference, String taskId) async {
    final found = await _findTask(projectReference, taskId);
    final updatedList = found.taskList.withoutTask(taskId);
    await apiClient.updateBlockData(found.block.id, updatedList.toData());
    return TaskChange(
      project: found.project,
      task: found.taskList.findTask(taskId)!,
    );
  }

  Future<_FoundTask> _findTask(String projectReference, String taskId) async {
    final project = await findProject(apiClient, projectReference);
    final blocks = await apiClient.listBlocks(project.id);
    final block = requireTasksBlock(blocks, project);
    final taskList = TaskList.fromData(block.data);
    if (taskList.findTask(taskId) == null) {
      throw ActionException('Aucune tâche $taskId dans ${project.name}.');
    }
    return _FoundTask(project: project, block: block, taskList: taskList);
  }
}

/// Une tâche trouvée, avec son projet et son bloc.
class _FoundTask {
  const _FoundTask({
    required this.project,
    required this.block,
    required this.taskList,
  });

  final Project project;
  final Block block;
  final TaskList taskList;
}
