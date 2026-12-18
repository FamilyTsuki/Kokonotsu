const _numberField = 'number';
const _titleField = 'title';
const _messageField = 'message';
const _sentAtField = 'sent_at';

/// Notification gardée par le serveur, numérotée dans l'ordre d'envoi.
class StoredNotification {
  const StoredNotification({
    required this.number,
    required this.title,
    required this.message,
    required this.sentAt,
  });

  final int number;
  final String title;
  final String message;
  final DateTime sentAt;

  Map<String, Object?> toJson() {
    return {
      _numberField: number,
      _titleField: title,
      _messageField: message,
      _sentAtField: sentAt.toUtc().toIso8601String(),
    };
  }
}
