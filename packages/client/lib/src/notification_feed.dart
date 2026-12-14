const _notificationsKey = 'notifications';
const _lastNumberKey = 'last_number';
const _numberKey = 'number';
const _titleKey = 'title';
const _messageKey = 'message';
const _sentAtKey = 'sent_at';

/// Notification envoyée par le serveur, à afficher sur l'appareil.
class ReceivedNotification {
  const ReceivedNotification({
    required this.number,
    required this.title,
    required this.message,
    required this.sentAt,
  });

  factory ReceivedNotification.fromJson(Object? json) {
    if (json is! Map) {
      throw const FormatException('A notification must be an object.');
    }
    final number = json[_numberKey];
    final title = json[_titleKey];
    final message = json[_messageKey];
    final sentAt = json[_sentAtKey];
    if (number is! int || title is! String || message is! String) {
      throw const FormatException('A notification has invalid fields.');
    }
    if (sentAt is! String) {
      throw const FormatException('Field "$_sentAtKey" must be a string.');
    }
    return ReceivedNotification(
      number: number,
      title: title,
      message: message,
      sentAt: DateTime.parse(sentAt),
    );
  }

  final int number;
  final String title;
  final String message;
  final DateTime sentAt;
}

/// Notifications plus récentes qu'un numéro, et numéro de la dernière.
class NotificationFeed {
  const NotificationFeed({
    required this.notifications,
    required this.lastNumber,
  });

  factory NotificationFeed.fromJson(Object? json) {
    if (json is! Map) {
      throw const FormatException('The notification feed must be an object.');
    }
    final rawNotifications = json[_notificationsKey];
    if (rawNotifications is! List) {
      throw const FormatException('Field "$_notificationsKey" must be a list.');
    }
    final lastNumber = json[_lastNumberKey];
    if (lastNumber is! int) {
      throw const FormatException('Field "$_lastNumberKey" must be a number.');
    }

    final notifications = <ReceivedNotification>[];
    for (final rawNotification in rawNotifications) {
      notifications.add(ReceivedNotification.fromJson(rawNotification));
    }
    return NotificationFeed(
      notifications: notifications,
      lastNumber: lastNumber,
    );
  }

  /// Notifications de la plus ancienne à la plus récente.
  final List<ReceivedNotification> notifications;

  /// Numéro de la dernière notification du serveur, ou 0 s'il n'y en a aucune.
  final int lastNumber;
}
