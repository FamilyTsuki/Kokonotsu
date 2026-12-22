import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_milestones_block/kokonotsu_milestones_block.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

import '../blocks/journal/journal_output.dart';
import '../blocks/links/links_output.dart';
import 'koko_command.dart';

const _doneMark = '[x]';
const _todoMark = '[ ]';

/// `koko show <projet>` : affiche l'avancement, les tâches, les étapes, les
/// liens et le journal d'un projet.
class ShowCommand extends KokoCommand {
  ShowCommand(super.context);

  @override
  String get name {
    return 'show';
  }

  @override
  String get description {
    return 'Affiche l\'avancement, les tâches, les étapes, les liens et le '
        'journal d\'un projet.';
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

    _writeTasks(readTasks(details.blocks));
    _writeMilestones(readMilestones(details.blocks));
    writeLinks(context.output, readLinks(details.blocks));
    writeJournal(context.output, readJournal(details.blocks));
  }

  void _writeTasks(List<Task> tasks) {
    if (tasks.isEmpty) {
      context.output.writeln('Aucune tâche.');
      return;
    }
    for (final task in tasks) {
      var line = '${_mark(task.done)} ${task.id}  ${task.title}';
      final due = task.due;
      if (due != null) {
        line = '$line  (échéance ${due.toIso()})';
      }
      context.output.writeln(line);
    }
  }

  void _writeMilestones(List<Milestone> milestones) {
    if (milestones.isEmpty) {
      return;
    }
    context.output.writeln('Étapes :');
    for (final milestone in milestones) {
      var line =
          '${_mark(milestone.reached)} ${milestone.id}  ${milestone.title}';
      final target = milestone.target;
      if (target != null) {
        line = '$line  (prévue le ${target.toIso()})';
      }
      context.output.writeln(line);
    }
  }

  String _mark(bool finished) {
    if (finished) {
      return _doneMark;
    }
    return _todoMark;
  }
}
