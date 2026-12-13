import 'package:postgres/postgres.dart';

import 'reminder.dart';
import 'reminder_log.dart';

const _blockIdColumn = 'block_id';
const _taskIdColumn = 'task_id';
const _dueDateColumn = 'due_date';
const _kindColumn = 'kind';
const _sentAtColumn = 'sent_at';

const _selectSentReminder = '''
  SELECT 1 FROM sent_reminders
  WHERE block_id = @block_id AND task_id = @task_id
    AND due_date = @due_date AND kind = @kind
''';
const _insertSentReminder = '''
  INSERT INTO sent_reminders (block_id, task_id, due_date, kind, sent_at)
  VALUES (@block_id, @task_id, @due_date, @kind, @sent_at)
  ON CONFLICT DO NOTHING
''';

/// Rappels envoyés gardés dans PostgreSQL.
class PostgresReminderLog implements ReminderLog {
  PostgresReminderLog(this._pool);

  final Pool<void> _pool;

  @override
  Future<bool> wasSent(Reminder reminder) async {
    final result = await _pool.execute(
      Sql.named(_selectSentReminder),
      parameters: _keyParameters(reminder),
    );
    return result.isNotEmpty;
  }

  @override
  Future<void> markSent(Reminder reminder, DateTime sentAt) async {
    final parameters = _keyParameters(reminder);
    parameters[_sentAtColumn] = TypedValue(Type.timestampTz, sentAt);
    await _pool.execute(Sql.named(_insertSentReminder), parameters: parameters);
  }

  Map<String, Object?> _keyParameters(Reminder reminder) {
    return {
      _blockIdColumn: reminder.blockId,
      _taskIdColumn: reminder.taskId,
      _dueDateColumn: reminder.due.toIso(),
      _kindColumn: reminder.kind.storageName,
    };
  }
}
