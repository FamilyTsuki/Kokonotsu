import 'package:kokonotsu_actions/kokonotsu_actions.dart';

import '../../commands/koko_command.dart';

/// `koko task rename <projet> <id> <titre>` : change le titre d'une tâche.
class TaskRenameCommand extends KokoCommand {
  TaskRenameCommand(super.context);

  @override
  String get name {
    return 'rename';
  }

  @override
  String get description {
    return 'Change le titre d\'une tâche.';
  }

  @override
  String get invocation {
    return 'koko task rename <projet> <id> <titre>';
  }

  @override
  Future<void> run() async {
    final change = await context.connect().renameTask(
      readArgument(0, 'projet'),
      readArgument(1, 'id'),
      readRemainingArguments(2, 'titre'),
    );
    context.output.writeln(
      'Tâche ${change.task.id} renommée dans ${change.project.name} : '
      '${change.task.title}',
    );
  }
}
