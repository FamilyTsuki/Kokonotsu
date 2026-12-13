import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

import 'koko_command.dart';

const _noDueWord = 'aucune';

/// `koko task due <projet> <id> <date|aucune>` : change l'échéance d'une tâche.
class TaskDueCommand extends KokoCommand {
  TaskDueCommand(super.context);

  @override
  String get name {
    return 'due';
  }

  @override
  String get description {
    return 'Donne une échéance (AAAA-MM-JJ) à une tâche, ou « $_noDueWord » pour l\'enlever.';
  }

  @override
  String get invocation {
    return 'koko task due <projet> <id> <date|$_noDueWord>';
  }

  @override
  Future<void> run() async {
    final projectReference = readArgument(0, 'projet');
    final taskId = readArgument(1, 'id');
    final due = _readDue(readArgument(2, 'date'));

    final change = await context.connect().setTaskDue(
      projectReference,
      taskId,
      due,
    );
    if (due == null) {
      context.output.writeln(
        'Tâche ${change.task.id} sans échéance : ${change.task.title}',
      );
      return;
    }
    context.output.writeln(
      'Tâche ${change.task.id} à rendre le ${due.toIso()} : ${change.task.title}',
    );
  }

  DueDate? _readDue(String text) {
    if (text == _noDueWord) {
      return null;
    }
    return parseDueDate(text);
  }
}
