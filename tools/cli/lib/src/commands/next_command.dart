import 'package:args/command_runner.dart';
import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

import 'koko_command.dart';

const _limitOption = 'limit';
const _allFlag = 'all';
const _defaultLimit = '15';
const _noDueLabel = 'sans date ';

/// `koko next` : les prochaines tâches à faire, tous projets confondus.
class NextCommand extends KokoCommand {
  NextCommand(super.context) {
    argParser.addOption(
      _limitOption,
      abbr: 'n',
      defaultsTo: _defaultLimit,
      help: 'Nombre de tâches affichées.',
    );
    argParser.addFlag(
      _allFlag,
      abbr: 'a',
      negatable: false,
      help: 'Afficher toutes les tâches.',
    );
  }

  @override
  String get name {
    return 'next';
  }

  @override
  String get description {
    return 'Affiche les prochaines tâches de tous les projets, les plus '
        'urgentes d\'abord.';
  }

  @override
  String get invocation {
    return 'koko next [--limit <nombre>] [--all]';
  }

  @override
  Future<void> run() async {
    final openTasks = await context.connect().nextTasks(limit: _readLimit());
    if (openTasks.isEmpty) {
      context.output.writeln('Rien à faire.');
      return;
    }
    for (final openTask in openTasks) {
      context.output.writeln(_formatLine(openTask));
    }
  }

  int? _readLimit() {
    if (argResults!.flag(_allFlag)) {
      return null;
    }
    final text = argResults!.option(_limitOption)!;
    final limit = int.tryParse(text);
    if (limit == null || limit < 1) {
      throw UsageException(
        'Nombre « $text » invalide : utiliser un entier positif.',
        usage,
      );
    }
    return limit;
  }

  /// Ligne `échéance  projet #id  titre`, l'id servant à `koko task done`.
  String _formatLine(OpenTask openTask) {
    final due = openTask.task.due;
    var dueLabel = _noDueLabel;
    if (due != null) {
      dueLabel = due.toIso();
    }
    return '$dueLabel  ${openTask.project.name} #${openTask.task.id}  '
        '${openTask.task.title}';
  }
}
