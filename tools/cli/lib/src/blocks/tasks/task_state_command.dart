import '../../commands/koko_command.dart';

/// `koko task done|undo <projet> <id>` : marque une tâche faite ou à faire.
class TaskStateCommand extends KokoCommand {
  TaskStateCommand.done(super.context)
    : name = 'done',
      description = 'Marque une tâche comme faite.',
      _done = true,
      _stateLabel = 'faite';

  TaskStateCommand.undo(super.context)
    : name = 'undo',
      description = 'Remet une tâche à faire.',
      _done = false,
      _stateLabel = 'à faire';

  @override
  final String name;

  @override
  final String description;

  final bool _done;
  final String _stateLabel;

  @override
  String get invocation {
    return 'koko task $name <projet> <id>';
  }

  @override
  Future<void> run() async {
    final change = await context.connect().setTaskDone(
      readArgument(0, 'projet'),
      readArgument(1, 'id'),
      done: _done,
    );
    context.output.writeln(
      'Tâche ${change.task.id} $_stateLabel : ${change.task.title}',
    );
  }
}
