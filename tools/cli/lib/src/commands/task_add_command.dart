import 'package:kokonotsu_client/kokonotsu_client.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

import '../project_lookup.dart';
import '../tasks_block_lookup.dart';
import 'koko_command.dart';

/// `koko task add <projet> <titre>` : ajoute une tâche à un projet.
class TaskAddCommand extends KokoCommand {
  TaskAddCommand(super.context);

  @override
  String get name {
    return 'add';
  }

  @override
  String get description {
    return 'Ajoute une tâche à un projet (crée le bloc tâches si besoin).';
  }

  @override
  String get invocation {
    return 'koko task add <projet> <titre>';
  }

  @override
  Future<void> run() async {
    final apiClient = context.connect();
    final project = await findProject(apiClient, readArgument(0, 'projet'));
    final title = readRemainingArguments(1, 'titre');

    final tasksBlock = await _findOrAddTasksBlock(apiClient, project);
    final updatedList = TaskList.fromData(tasksBlock.data).withNewTask(title);
    await apiClient.updateBlockData(tasksBlock.id, updatedList.toData());
    final newTask = updatedList.tasks.last;
    context.output.writeln(
      'Tâche ${newTask.id} ajoutée à ${project.name} : ${newTask.title}',
    );
  }

  Future<Block> _findOrAddTasksBlock(
    ApiClient apiClient,
    Project project,
  ) async {
    final blocks = await apiClient.listBlocks(project.id);
    final existingBlock = findTasksBlock(blocks);
    if (existingBlock != null) {
      return existingBlock;
    }
    return apiClient.addBlock(project.id, const TasksBlockType().id);
  }
}
