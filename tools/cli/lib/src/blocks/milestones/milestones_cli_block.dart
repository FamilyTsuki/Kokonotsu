import 'package:args/command_runner.dart';
import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_milestones_block/kokonotsu_milestones_block.dart';

import '../../cli_block.dart';
import '../../koko_context.dart';
import 'milestone_command.dart';
import 'milestones_output.dart';

/// Bloc étapes dans `koko`.
class MilestonesCliBlock extends CliBlock {
  const MilestonesCliBlock();

  @override
  BlockType get type {
    return const MilestonesBlockType();
  }

  @override
  List<Command<void>> buildCommands(KokoContext context) {
    return [MilestoneCommand(context)];
  }

  @override
  void writeDetails(StringSink output, List<Block> blocks) {
    writeMilestones(output, readMilestones(blocks));
  }
}
