import 'package:kokonotsu_actions/kokonotsu_actions.dart';

import '../../commands/koko_command.dart';

/// `koko milestone target <projet> <id> <date|aucune>` : change la date cible.
class MilestoneTargetCommand extends KokoCommand {
  MilestoneTargetCommand(super.context);

  @override
  String get name {
    return 'target';
  }

  @override
  String get description {
    return 'Donne une date cible (AAAA-MM-JJ) à une étape, ou « $noDateWord » pour l\'enlever.';
  }

  @override
  String get invocation {
    return 'koko milestone target <projet> <id> <date|$noDateWord>';
  }

  @override
  Future<void> run() async {
    final projectReference = readArgument(0, 'projet');
    final milestoneId = readArgument(1, 'id');
    final target = parseOptionalDate(readArgument(2, 'date'));

    final change = await context.connect().setMilestoneTarget(
      projectReference,
      milestoneId,
      target,
    );
    final milestone = change.milestone;
    if (target == null) {
      context.output.writeln(
        'Étape ${milestone.id} sans date cible : ${milestone.title}',
      );
      return;
    }
    context.output.writeln(
      'Étape ${milestone.id} prévue le ${target.toIso()} : ${milestone.title}',
    );
  }
}
