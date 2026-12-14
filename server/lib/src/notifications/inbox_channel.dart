import 'notification.dart';
import 'notification_channel.dart';
import 'notification_inbox.dart';

/// Garde chaque notification pour que les appareils viennent la chercher et
/// l'affichent eux-mêmes, comme l'app de bureau Linux.
class InboxChannel implements NotificationChannel {
  InboxChannel({required this.inbox, required this.now});

  final NotificationInbox inbox;
  final DateTime Function() now;

  @override
  String get name {
    return 'app';
  }

  @override
  Future<void> send(Notification notification) async {
    await inbox.add(notification, now());
  }
}
