import 'package:args/command_runner.dart';

import '../koko_context.dart';
import 'task_add_command.dart';
import 'task_due_command.dart';
import 'task_state_command.dart';

/// `koko task` : regroupe les commandes sur les tâches.
class TaskCommand extends Command<void> {
  TaskCommand(KokoContext context) {
    addSubcommand(TaskAddCommand(context));
    addSubcommand(TaskStateCommand.done(context));
    addSubcommand(TaskStateCommand.undo(context));
    addSubcommand(TaskDueCommand(context));
  }

  @override
  String get name {
    return 'task';
  }

  @override
  String get description {
    return 'Ajoute, coche ou date des tâches.';
  }
}
