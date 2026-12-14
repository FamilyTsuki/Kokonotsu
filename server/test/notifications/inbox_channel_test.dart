import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:test/test.dart';

void main() {
  test(
    'keeps the notification in the inbox with the time it was sent',
    () async {
      final inbox = InMemoryNotificationInbox();
      final sentAt = DateTime.utc(2026, 12, 14, 9);
      DateTime now() {
        return sentAt;
      }

      await InboxChannel(
        inbox: inbox,
        now: now,
      ).send(const Notification(title: 'Kokonotsu', message: 'Salut'));

      final stored = (await inbox.listAfter(0, limit: 10)).notifications.single;
      expect(stored.title, 'Kokonotsu');
      expect(stored.message, 'Salut');
      expect(stored.sentAt, sentAt);
    },
  );
}
