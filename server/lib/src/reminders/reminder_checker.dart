import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

import '../blocks/block_repository.dart';
import '../notifications/notifier.dart';
import '../project_repository.dart';
import 'due_reminders.dart';
import 'reminder.dart';
import 'reminder_log.dart';

/// Cherche les tâches qui arrivent à échéance et envoie les rappels.
class ReminderChecker {
  ReminderChecker({
    required this.projectRepository,
    required this.blockRepository,
    required this.reminderLog,
    required this.notifier,
    required this.now,
    required this.reminderHour,
  });

  final ProjectRepository projectRepository;
  final BlockRepository blockRepository;
  final ReminderLog reminderLog;
  final Notifier notifier;

  /// Heure locale du serveur.
  final DateTime Function() now;

  /// Pas de rappel avant cette heure (locale).
  final int reminderHour;

  /// Envoie les rappels du jour pas encore envoyés et renvoie leur nombre.
  Future<int> check() async {
    final currentTime = now();
    if (!notifier.hasChannels || currentTime.hour < reminderHour) {
      return 0;
    }

    var sentCount = 0;
    for (final reminder in await _findReminders(
      DueDate.fromDateTime(currentTime),
    )) {
      if (await _sendOnce(reminder, currentTime)) {
        sentCount += 1;
      }
    }
    return sentCount;
  }

  Future<List<Reminder>> _findReminders(DueDate today) async {
    final reminders = <Reminder>[];
    for (final project in await projectRepository.listProjects()) {
      if (project.isDeleted) {
        continue;
      }
      final blocks = await blockRepository.listActiveBlocks(project.id);
      reminders.addAll(
        findDueReminders(project: project, blocks: blocks, today: today),
      );
    }
    return reminders;
  }

  Future<bool> _sendOnce(Reminder reminder, DateTime currentTime) async {
    if (await reminderLog.wasSent(reminder)) {
      return false;
    }
    final report = await notifier.send(reminder.toNotification());
    if (report.sentChannels.isEmpty) {
      return false;
    }
    await reminderLog.markSent(reminder, currentTime.toUtc());
    return true;
  }
}
