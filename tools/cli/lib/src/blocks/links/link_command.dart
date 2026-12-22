import 'package:args/command_runner.dart';

import '../../koko_context.dart';
import 'link_add_command.dart';
import 'link_remove_command.dart';

/// `koko link` : regroupe les commandes sur les liens.
class LinkCommand extends Command<void> {
  LinkCommand(KokoContext context) {
    addSubcommand(LinkAddCommand(context));
    addSubcommand(LinkRemoveCommand(context));
  }

  @override
  String get name {
    return 'link';
  }

  @override
  String get description {
    return 'Ajoute ou supprime les liens d\'un projet.';
  }
}
