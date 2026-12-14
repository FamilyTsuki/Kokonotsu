import 'package:kokonotsu_actions/kokonotsu_actions.dart';

import '../../commands/koko_command.dart';

/// `koko link add <projet> <adresse> <titre>` : ajoute un lien à un projet.
class LinkAddCommand extends KokoCommand {
  LinkAddCommand(super.context);

  @override
  String get name {
    return 'add';
  }

  @override
  String get description {
    return 'Ajoute un lien (crée le bloc liens si besoin).';
  }

  @override
  String get invocation {
    return 'koko link add <projet> <adresse> <titre>';
  }

  @override
  Future<void> run() async {
    final change = await context.connect().addLink(
      readArgument(0, 'projet'),
      readRemainingArguments(2, 'titre'),
      readArgument(1, 'adresse'),
    );
    context.output.writeln(
      'Lien ${change.link.id} ajouté à ${change.project.name} : '
      '${change.link.title} (${change.link.url})',
    );
  }
}
