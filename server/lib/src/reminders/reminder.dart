import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

import '../notifications/notification.dart';

/// Moment du rappel par rapport à l'échéance.
enum ReminderKind {
  dayBefore('day_before', 'Échéance demain'),
  dueDay('due_day', 'Échéance aujourd\'hui');

  const ReminderKind(this.storageName, this.title);

  /// Nom gardé en base.
  final String storageName;

  /// Titre de la notification.
  final String title;
}

/// Rappel à envoyer pour une tâche qui arrive à échéance.
class Reminder {
  const Reminder({
    required this.blockId,
    required this.taskId,
    required this.projectName,
    required this.taskTitle,
    required this.due,
    required this.kind,
  });

  final String blockId;
  final String taskId;
  final String projectName;
  final String taskTitle;
  final DueDate due;
  final ReminderKind kind;

  Notification toNotification() {
    return Notification(
      title: kind.title,
      message: '$projectName : $taskTitle (${due.toIso()})',
    );
  }
}
