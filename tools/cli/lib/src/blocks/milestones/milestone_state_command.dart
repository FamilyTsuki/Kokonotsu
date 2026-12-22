import 'package:kokonotsu_actions/kokonotsu_actions.dart';

import '../../commands/koko_command.dart';

/// `koko milestone reach|reopen <projet> <id>` : valide une étape ou la rouvre.
class MilestoneStateCommand extends KokoCommand {
  MilestoneStateCommand.reach(super.context)
    : name = 'reach',
      description = 'Marque une étape comme atteinte.',
      _reached = true,
      _stateLabel = 'atteinte';

  MilestoneStateCommand.reopen(super.context)
    : name = 'reopen',
      description = 'Remet une étape à atteindre.',
      _reached = false,
      _stateLabel = 'à atteindre';

  @override
  final String name;

  @override
  final String description;

  final bool _reached;
  final String _stateLabel;

  @override
  String get invocation {
    return 'koko milestone $name <projet> <id>';
  }

  @override
  Future<void> run() async {
    final change = await context.connect().setMilestoneReached(
      readArgument(0, 'projet'),
      readArgument(1, 'id'),
      reached: _reached,
    );
    context.output.writeln(
      'Étape ${change.milestone.id} $_stateLabel : ${change.milestone.title}',
    );
  }
}
