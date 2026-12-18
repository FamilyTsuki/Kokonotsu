import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:test/test.dart';

final sentAt = DateTime.utc(2026, 12, 14, 9);

void main() {
  test('numbers notifications in the order they are sent', () async {
    final inbox = InMemoryNotificationInbox();

    final first = await inbox.add(
      const Notification(title: 'A', message: 'Premier'),
      sentAt,
    );
    final second = await inbox.add(
      const Notification(title: 'B', message: 'Second'),
      sentAt,
    );

    expect(first.number, 1);
    expect(second.number, 2);
  });

  test('lists the notifications after a number', () async {
    final inbox = InMemoryNotificationInbox();
    await inbox.add(const Notification(title: 'A', message: '1'), sentAt);
    await inbox.add(const Notification(title: 'B', message: '2'), sentAt);
    await inbox.add(const Notification(title: 'C', message: '3'), sentAt);

    final page = await inbox.listAfter(1, limit: 1);

    expect(page.notifications.single.title, 'B');
    expect(page.lastNumber, 3);
  });

  test('an empty inbox has no last number', () async {
    final page = await InMemoryNotificationInbox().listAfter(0, limit: 10);

    expect(page.notifications, isEmpty);
    expect(page.lastNumber, 0);
  });
}
