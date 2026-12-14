import 'package:args/command_runner.dart';

import '../../koko_context.dart';
import 'journal_add_command.dart';

/// `koko journal` : regroupe les commandes sur le journal.
class JournalCommand extends Command<void> {
  JournalCommand(KokoContext context) {
    addSubcommand(JournalAddCommand(context));
  }

  @override
  String get name {
    return 'journal';
  }

  @override
  String get description {
    return 'Écrit dans le journal d\'un projet.';
  }
}
