import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

import '../cli_exception.dart';
import '../project_lookup.dart';
import '../tasks_block_lookup.dart';
import 'koko_command.dart';

/// `koko task done|undo <projet> <id>` : marque une tâche faite ou à faire.
class TaskStateCommand extends KokoCommand {
  TaskStateCommand.done(super.context)
    : name = 'done',
      description = 'Marque une tâche comme faite.',
      _done = true,
      _stateLabel = 'faite';

  TaskStateCommand.undo(super.context)
    : name = 'undo',
      description = 'Remet une tâche à faire.',
      _done = false,
      _stateLabel = 'à faire';

  @override
  final String name;

  @override
  final String description;

  final bool _done;
  final String _stateLabel;

  @override
  String get invocation {
    return 'koko task $name <projet> <id>';
  }

  @override
  Future<void> run() async {
    final apiClient = context.connect();
    final project = await findProject(apiClient, readArgument(0, 'projet'));
    final taskId = readArgument(1, 'id');
    final blocks = await apiClient.listBlocks(project.id);
    final tasksBlock = requireTasksBlock(blocks, project);

    final taskList = TaskList.fromData(tasksBlock.data);
    final task = taskList.findTask(taskId);
    if (task == null) {
      throw CliException('Aucune tâche $taskId dans ${project.name}.');
    }

    final updatedList = taskList.withTaskDone(taskId, done: _done);
    await apiClient.updateBlockData(tasksBlock.id, updatedList.toData());
    context.output.writeln('Tâche $taskId $_stateLabel : ${task.title}');
  }
}
