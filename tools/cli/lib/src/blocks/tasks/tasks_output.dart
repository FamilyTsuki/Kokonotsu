import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

import '../../commands/check_mark.dart';

/// Écrit les tâches dans [output], une par ligne avec sa case, son id et son
/// échéance.
void writeTasks(StringSink output, List<Task> tasks) {
  if (tasks.isEmpty) {
    output.writeln('Aucune tâche.');
    return;
  }
  for (final task in tasks) {
    var line = '${checkMark(task.done)} ${task.id}  ${task.title}';
    final due = task.due;
    if (due != null) {
      line = '$line  (échéance ${due.toIso()})';
    }
    output.writeln(line);
  }
}
