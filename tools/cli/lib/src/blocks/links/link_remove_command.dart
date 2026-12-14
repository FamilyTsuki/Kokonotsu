import 'package:kokonotsu_actions/kokonotsu_actions.dart';

import '../../commands/koko_command.dart';

/// `koko link remove <projet> <id>` : supprime un lien d'un projet.
class LinkRemoveCommand extends KokoCommand {
  LinkRemoveCommand(super.context);

  @override
  String get name {
    return 'remove';
  }

  @override
  String get description {
    return 'Supprime un lien.';
  }

  @override
  String get invocation {
    return 'koko link remove <projet> <id>';
  }

  @override
  Future<void> run() async {
    final change = await context.connect().removeLink(
      readArgument(0, 'projet'),
      readArgument(1, 'id'),
    );
    context.output.writeln(
      'Lien ${change.link.id} supprimé de ${change.project.name} : '
      '${change.link.title}',
    );
  }
}
