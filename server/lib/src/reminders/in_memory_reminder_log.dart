import 'reminder.dart';
import 'reminder_log.dart';

/// Rappels envoyés gardés en mémoire, pour les tests.
class InMemoryReminderLog implements ReminderLog {
  final Set<String> _sentKeys = {};

  @override
  Future<bool> wasSent(Reminder reminder) async {
    return _sentKeys.contains(_keyOf(reminder));
  }

  @override
  Future<void> markSent(Reminder reminder, DateTime sentAt) async {
    _sentKeys.add(_keyOf(reminder));
  }

  String _keyOf(Reminder reminder) {
    return [
      reminder.blockId,
      reminder.taskId,
      reminder.due.toIso(),
      reminder.kind.storageName,
    ].join('|');
  }
}
