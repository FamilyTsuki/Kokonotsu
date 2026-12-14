import 'notification.dart';
import 'stored_notification.dart';

/// Les notifications après un numéro, et le numéro de la dernière envoyée.
class NotificationPage {
  const NotificationPage({
    required this.notifications,
    required this.lastNumber,
  });

  final List<StoredNotification> notifications;

  /// Numéro de la dernière notification gardée, ou 0 s'il n'y en a aucune.
  final int lastNumber;
}

/// Notifications gardées pour que les appareils les affichent eux-mêmes.
abstract class NotificationInbox {
  Future<StoredNotification> add(Notification notification, DateTime sentAt);

  /// Au plus [limit] notifications de numéro supérieur à [afterNumber],
  /// de la plus ancienne à la plus récente.
  Future<NotificationPage> listAfter(int afterNumber, {required int limit});
}
