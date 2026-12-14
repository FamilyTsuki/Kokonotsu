import 'package:args/command_runner.dart';
import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

import '../../cli_block.dart';
import '../../koko_context.dart';
import 'task_command.dart';
import 'tasks_output.dart';

/// Bloc tâches dans `koko`.
class TasksCliBlock extends CliBlock {
  const TasksCliBlock();

  @override
  BlockType get type {
    return const TasksBlockType();
  }

  @override
  List<Command<void>> buildCommands(KokoContext context) {
    return [TaskCommand(context)];
  }

  @override
  void writeDetails(StringSink output, List<Block> blocks) {
    writeTasks(output, readTasks(blocks));
  }
}
