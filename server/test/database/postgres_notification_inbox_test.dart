import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:postgres/postgres.dart' hide Notification;
import 'package:test/test.dart';

import 'test_database.dart';

final sentAt = DateTime.utc(2026, 12, 14, 9);

void main() {
  final config = readTestDatabaseConfig();

  group('PostgresNotificationInbox', () {
    late Pool<void> pool;
    late PostgresNotificationInbox inbox;

    setUp(() async {
      pool = openDatabasePool(config!);
      await runMigrations(pool, migrations);
      await pool.execute('DELETE FROM notifications');
      inbox = PostgresNotificationInbox(pool);
    });

    tearDown(() async {
      await pool.close();
    });

    test('keeps notifications in the order they are sent', () async {
      final first = await inbox.add(
        const Notification(title: 'A', message: 'Premier'),
        sentAt,
      );
      final second = await inbox.add(
        const Notification(title: 'B', message: 'Second'),
        sentAt,
      );

      final page = await inbox.listAfter(first.number - 1, limit: 10);

      expect(second.number, greaterThan(first.number));
      expect(page.notifications, hasLength(2));
      expect(page.notifications.first.message, 'Premier');
      expect(page.notifications.first.sentAt, sentAt);
      expect(page.lastNumber, second.number);
    });

    test('lists only the notifications after a number', () async {
      final first = await inbox.add(
        const Notification(title: 'A', message: 'Premier'),
        sentAt,
      );
      await inbox.add(
        const Notification(title: 'B', message: 'Second'),
        sentAt,
      );

      final page = await inbox.listAfter(first.number, limit: 10);

      expect(page.notifications.single.title, 'B');
    });

    test('an empty inbox has no last number', () async {
      final page = await inbox.listAfter(0, limit: 10);

      expect(page.notifications, isEmpty);
      expect(page.lastNumber, 0);
    });
  }, skip: databaseSkipReason(config));
}
