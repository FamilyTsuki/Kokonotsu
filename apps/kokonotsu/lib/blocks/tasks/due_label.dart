import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

const _dayWidth = 2;

/// Échéance affichée à l'utilisateur, par exemple « 20/12/2026 ».
String formatDueDate(DueDate due) {
  final day = '${due.day}'.padLeft(_dayWidth, '0');
  final month = '${due.month}'.padLeft(_dayWidth, '0');
  return '$day/$month/${due.year}';
}

/// Une tâche pas faite dont l'échéance est passée.
bool isOverdue(Task task, DueDate today) {
  final due = task.due;
  if (due == null || task.done) {
    return false;
  }
  return due.compareTo(today) < 0;
}
