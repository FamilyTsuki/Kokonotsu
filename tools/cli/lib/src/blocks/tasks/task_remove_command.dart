import 'package:kokonotsu_actions/kokonotsu_actions.dart';

import '../../commands/koko_command.dart';

/// `koko task remove <projet> <id>` : supprime une tâche.
class TaskRemoveCommand extends KokoCommand {
  TaskRemoveCommand(super.context);

  @override
  String get name {
    return 'remove';
  }

  @override
  String get description {
    return 'Supprime une tâche.';
  }

  @override
  String get invocation {
    return 'koko task remove <projet> <id>';
  }

  @override
  Future<void> run() async {
    final change = await context.connect().removeTask(
      readArgument(0, 'projet'),
      readArgument(1, 'id'),
    );
    context.output.writeln(
      'Tâche ${change.task.id} supprimée de ${change.project.name} : '
      '${change.task.title}',
    );
  }
}
