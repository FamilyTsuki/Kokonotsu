import 'reminder.dart';

/// Rappels déjà envoyés, pour ne jamais prévenir deux fois.
abstract class ReminderLog {
  Future<bool> wasSent(Reminder reminder);

  Future<void> markSent(Reminder reminder, DateTime sentAt);
}
