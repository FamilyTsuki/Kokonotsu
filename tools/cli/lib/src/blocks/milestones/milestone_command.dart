import 'package:args/command_runner.dart';

import '../../koko_context.dart';
import 'milestone_add_command.dart';
import 'milestone_state_command.dart';
import 'milestone_target_command.dart';

/// `koko milestone` : regroupe les commandes sur les étapes.
class MilestoneCommand extends Command<void> {
  MilestoneCommand(KokoContext context) {
    addSubcommand(MilestoneAddCommand(context));
    addSubcommand(MilestoneStateCommand.reach(context));
    addSubcommand(MilestoneStateCommand.reopen(context));
    addSubcommand(MilestoneTargetCommand(context));
  }

  @override
  String get name {
    return 'milestone';
  }

  @override
  String get description {
    return 'Ajoute, valide ou date des étapes.';
  }
}
