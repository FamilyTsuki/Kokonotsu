import 'package:kokonotsu_core/kokonotsu_core.dart';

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
    final details = await context.connect().getProject(
      readArgument(0, 'projet'),
    );
    final progressLabel = formatProgress(details.progress);
    context.output.writeln('${details.project.name} : $progressLabel');

    if (details.tasks.isEmpty) {
      context.output.writeln('Aucune tâche.');
      return;
    }
    for (final task in details.tasks) {
      var mark = _todoMark;
      if (task.done) {
        mark = _doneMark;
      }
      var line = '$mark ${task.id}  ${task.title}';
      final due = task.due;
      if (due != null) {
        line = '$line  (échéance ${due.toIso()})';
      }
      context.output.writeln(line);
    }
  }
}
