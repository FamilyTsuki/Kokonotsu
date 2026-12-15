import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

import '../project_lookup.dart';
import '../tasks_block_lookup.dart';
import 'koko_command.dart';

const _doneMark = '[x]';
const _todoMark = '[ ]';

/// `koko show <projet>` : affiche l'avancement et les tâches d'un projet.
class ShowCommand extends KokoCommand {
  ShowCommand(super.context);

  @override
  String get name {
    return 'show';
  }

  @override
  String get description {
    return 'Affiche l\'avancement et les tâches d\'un projet.';
  }

  @override
  String get invocation {
    return 'koko show <projet>';
  }

  @override
  Future<void> run() async {
    final apiClient = context.connect();
    final project = await findProject(apiClient, readArgument(0, 'projet'));
    final blocks = await apiClient.listBlocks(project.id);
    final progress = computeProjectProgress(blocks, context.registry);
    context.output.writeln('${project.name} : ${formatProgress(progress)}');

    final tasksBlock = findTasksBlock(blocks);
    if (tasksBlock == null) {
      context.output.writeln('Aucune tâche.');
      return;
    }
    _writeTasks(TaskList.fromData(tasksBlock.data));
  }

  void _writeTasks(TaskList taskList) {
    if (taskList.tasks.isEmpty) {
      context.output.writeln('Aucune tâche.');
      return;
    }
    for (final task in taskList.tasks) {
      var mark = _todoMark;
      if (task.done) {
        mark = _doneMark;
      }
      context.output.writeln('$mark ${task.id}  ${task.title}');
    }
  }
}
