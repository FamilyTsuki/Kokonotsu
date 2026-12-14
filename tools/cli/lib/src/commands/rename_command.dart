import 'package:kokonotsu_actions/kokonotsu_actions.dart';

import 'koko_command.dart';

/// `koko rename <projet> <nouveau nom>` : renomme un projet.
class RenameCommand extends KokoCommand {
  RenameCommand(super.context);

  @override
  String get name {
    return 'rename';
  }

  @override
  String get description {
    return 'Renomme un projet.';
  }

  @override
  String get invocation {
    return 'koko rename <projet> <nouveau nom>';
  }

  @override
  Future<void> run() async {
    final project = await context.connect().renameProject(
      readArgument(0, 'projet'),
      readRemainingArguments(1, 'nouveau nom'),
    );
    context.output.writeln('Projet renommé : ${project.name}');
  }
}
