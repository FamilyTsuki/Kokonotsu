import 'notification.dart';
import 'notification_inbox.dart';
import 'stored_notification.dart';

const _noNotificationNumber = 0;

/// Notifications gardées en mémoire, pour les tests.
class InMemoryNotificationInbox implements NotificationInbox {
  final List<StoredNotification> _notifications = [];

  @override
  Future<StoredNotification> add(
    Notification notification,
    DateTime sentAt,
  ) async {
    final stored = StoredNotification(
      number: _lastNumber() + 1,
      title: notification.title,
      message: notification.message,
      sentAt: sentAt,
    );
    _notifications.add(stored);
    return stored;
  }

  @override
  Future<NotificationPage> listAfter(
    int afterNumber, {
    required int limit,
  }) async {
    final newer = <StoredNotification>[];
    for (final notification in _notifications) {
      if (notification.number > afterNumber && newer.length < limit) {
        newer.add(notification);
      }
    }
    return NotificationPage(notifications: newer, lastNumber: _lastNumber());
  }

  int _lastNumber() {
    if (_notifications.isEmpty) {
      return _noNotificationNumber;
    }
    return _notifications.last.number;
  }
}
