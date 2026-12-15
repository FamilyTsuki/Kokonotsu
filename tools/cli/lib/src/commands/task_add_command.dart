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
    final change = await context.connect().addTask(
      readArgument(0, 'projet'),
      readRemainingArguments(1, 'titre'),
    );
    context.output.writeln(
      'Tâche ${change.task.id} ajoutée à ${change.project.name} : '
      '${change.task.title}',
    );
  }
}
