import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

import 'reminder.dart';

/// Rappels du jour pour les tâches pas encore faites de [project].
List<Reminder> findDueReminders({
  required Project project,
  required List<Block> blocks,
  required DueDate today,
}) {
  final tomorrow = today.addDays(1);
  final reminders = <Reminder>[];
  for (final block in _tasksBlocks(blocks)) {
    for (final task in TaskList.fromData(block.data).tasks) {
      final kind = _reminderKind(task, today, tomorrow);
      if (kind == null) {
        continue;
      }
      reminders.add(
        Reminder(
          blockId: block.id,
          taskId: task.id,
          projectName: project.name,
          taskTitle: task.title,
          due: task.due!,
          kind: kind,
        ),
      );
    }
  }
  return reminders;
}

List<Block> _tasksBlocks(List<Block> blocks) {
  final tasksTypeId = const TasksBlockType().id;
  final tasksBlocks = <Block>[];
  for (final block in blocks) {
    if (block.type == tasksTypeId && !block.isDeleted) {
      tasksBlocks.add(block);
    }
  }
  return tasksBlocks;
}

ReminderKind? _reminderKind(Task task, DueDate today, DueDate tomorrow) {
  if (task.done) {
    return null;
  }
  if (task.due == today) {
    return ReminderKind.dueDay;
  }
  if (task.due == tomorrow) {
    return ReminderKind.dayBefore;
  }
  return null;
}
