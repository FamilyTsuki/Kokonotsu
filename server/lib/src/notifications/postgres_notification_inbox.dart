import 'package:postgres/postgres.dart' hide Notification;

import 'notification.dart';
import 'notification_inbox.dart';
import 'stored_notification.dart';

const _numberColumn = 'number';
const _titleColumn = 'title';
const _messageColumn = 'message';
const _sentAtColumn = 'sent_at';
const _afterParameter = 'after';
const _limitParameter = 'limit';

const _insertNotification = '''
  INSERT INTO notifications (title, message, sent_at)
  VALUES (@title, @message, @sent_at)
  RETURNING number
''';
const _selectNotificationsAfter = '''
  SELECT number, title, message, sent_at FROM notifications
  WHERE number > @after
  ORDER BY number
  LIMIT @limit
''';
const _selectLastNumber = '''
  SELECT coalesce(max(number), 0) AS number FROM notifications
''';

/// Notifications gardées dans PostgreSQL.
class PostgresNotificationInbox implements NotificationInbox {
  PostgresNotificationInbox(this._pool);

  final Pool<void> _pool;

  @override
  Future<StoredNotification> add(
    Notification notification,
    DateTime sentAt,
  ) async {
    final result = await _pool.execute(
      Sql.named(_insertNotification),
      parameters: {
        _titleColumn: notification.title,
        _messageColumn: notification.message,
        _sentAtColumn: TypedValue(Type.timestampTz, sentAt),
      },
    );
    return StoredNotification(
      number: result.first.toColumnMap()[_numberColumn] as int,
      title: notification.title,
      message: notification.message,
      sentAt: sentAt,
    );
  }

  @override
  Future<NotificationPage> listAfter(
    int afterNumber, {
    required int limit,
  }) async {
    final rows = await _pool.execute(
      Sql.named(_selectNotificationsAfter),
      parameters: {_afterParameter: afterNumber, _limitParameter: limit},
    );
    final notifications = <StoredNotification>[];
    for (final row in rows) {
      notifications.add(_readNotification(row.toColumnMap()));
    }
    final lastNumberRows = await _pool.execute(_selectLastNumber);
    final lastNumber = lastNumberRows.first.toColumnMap()[_numberColumn] as int;
    return NotificationPage(
      notifications: notifications,
      lastNumber: lastNumber,
    );
  }

  StoredNotification _readNotification(Map<String, dynamic> columns) {
    final sentAt = columns[_sentAtColumn] as DateTime;
    return StoredNotification(
      number: columns[_numberColumn] as int,
      title: columns[_titleColumn] as String,
      message: columns[_messageColumn] as String,
      sentAt: sentAt.toUtc(),
    );
  }
}
