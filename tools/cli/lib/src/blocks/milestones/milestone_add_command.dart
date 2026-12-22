import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';

import '../../commands/koko_command.dart';

const _targetOption = 'target';

/// `koko milestone add <projet> <titre>` : ajoute une étape à un projet.
class MilestoneAddCommand extends KokoCommand {
  MilestoneAddCommand(super.context) {
    argParser.addOption(
      _targetOption,
      abbr: 't',
      help: 'Date cible au format AAAA-MM-JJ.',
    );
  }

  @override
  String get name {
    return 'add';
  }

  @override
  String get description {
    return 'Ajoute une étape à un projet (crée le bloc étapes si besoin).';
  }

  @override
  String get invocation {
    return 'koko milestone add [--target <date>] <projet> <titre>';
  }

  @override
  Future<void> run() async {
    final change = await context.connect().addMilestone(
      readArgument(0, 'projet'),
      readRemainingArguments(1, 'titre'),
      target: _readTarget(),
    );
    context.output.writeln(
      'Étape ${change.milestone.id} ajoutée à ${change.project.name} : '
      '${change.milestone.title}',
    );
  }

  DueDate? _readTarget() {
    final targetText = argResults!.option(_targetOption);
    if (targetText == null) {
      return null;
    }
    return parseDueDate(targetText);
  }
}
