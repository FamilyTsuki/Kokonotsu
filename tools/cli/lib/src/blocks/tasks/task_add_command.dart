import 'package:kokonotsu_core/kokonotsu_core.dart';

import '../../commands/koko_command.dart';

const _dueOption = 'due';

/// `koko task add <projet> <titre>` : ajoute une tâche à un projet.
class TaskAddCommand extends KokoCommand {
  TaskAddCommand(super.context) {
    argParser.addOption(
      _dueOption,
      abbr: 'd',
      help: 'Échéance au format AAAA-MM-JJ.',
    );
  }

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
    return 'koko task add [--due <date>] <projet> <titre>';
  }

  @override
  Future<void> run() async {
    final change = await context.connect().addTask(
      readArgument(0, 'projet'),
      readRemainingArguments(1, 'titre'),
      due: _readDue(),
    );
    context.output.writeln(
      'Tâche ${change.task.id} ajoutée à ${change.project.name} : '
      '${change.task.title}',
    );
  }

  DueDate? _readDue() {
    final dueText = argResults!.option(_dueOption);
    if (dueText == null) {
      return null;
    }
    return parseDueDate(dueText);
  }
}
