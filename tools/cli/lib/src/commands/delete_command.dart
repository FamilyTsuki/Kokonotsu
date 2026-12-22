import 'package:kokonotsu_actions/kokonotsu_actions.dart';

import 'koko_command.dart';

/// `koko delete <projet>` : supprime un projet et ses blocs.
class DeleteCommand extends KokoCommand {
  DeleteCommand(super.context);

  @override
  String get name {
    return 'delete';
  }

  @override
  String get description {
    return 'Supprime le projet et ses blocs, en conservant les notes.';
  }

  @override
  String get invocation {
    return 'koko delete <projet>';
  }

  @override
  Future<void> run() async {
    final project = await context.connect().deleteProject(
      readArgument(0, 'projet'),
    );
    context.output.writeln('Projet supprimé : ${project.name}');
  }
}
