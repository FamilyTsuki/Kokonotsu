import 'package:kokonotsu_actions/kokonotsu_actions.dart';

import '../../commands/koko_command.dart';

const _textOption = 'text';

/// `koko journal add <projet> <titre>` : écrit une note dans le journal d'un
/// projet.
class JournalAddCommand extends KokoCommand {
  JournalAddCommand(super.context) {
    argParser.addOption(_textOption, abbr: 'm', help: 'Texte de la note.');
  }

  @override
  String get name {
    return 'add';
  }

  @override
  String get description {
    return 'Écrit une note datée de maintenant (crée le bloc journal si besoin).';
  }

  @override
  String get invocation {
    return 'koko journal add [--text <texte>] <projet> <titre>';
  }

  @override
  Future<void> run() async {
    final change = await context.connect().addJournalEntry(
      readArgument(0, 'projet'),
      readRemainingArguments(1, 'titre'),
      text: argResults!.option(_textOption) ?? '',
    );
    context.output.writeln(
      'Note ${change.entry.id} écrite dans ${change.project.name} : '
      '${change.entry.title}',
    );
  }
}
