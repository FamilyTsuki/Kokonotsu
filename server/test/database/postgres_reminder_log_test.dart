import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

import 'test_database.dart';

const reminder = Reminder(
  blockId: 'block-1',
  taskId: '1',
  projectName: 'Kokonotsu',
  taskTitle: 'CLI',
  due: DueDate(2026, 12, 14),
  kind: ReminderKind.dayBefore,
);

void main() {
  final config = readTestDatabaseConfig();

  group('PostgresReminderLog', () {
    late Pool<void> pool;
    late PostgresReminderLog log;

    setUp(() async {
      pool = openDatabasePool(config!);
      await runMigrations(pool, migrations);
      await pool.execute('DELETE FROM sent_reminders');
      log = PostgresReminderLog(pool);
    });

    tearDown(() async {
      await pool.close();
    });

    test('remembers a sent reminder', () async {
      await log.markSent(reminder, DateTime.utc(2026, 12, 13, 8));

      expect(await log.wasSent(reminder), isTrue);
    });

    test('another kind of reminder is not sent yet', () async {
      await log.markSent(reminder, DateTime.utc(2026, 12, 13, 8));
      const dueDayReminder = Reminder(
        blockId: 'block-1',
        taskId: '1',
        projectName: 'Kokonotsu',
        taskTitle: 'CLI',
        due: DueDate(2026, 12, 14),
        kind: ReminderKind.dueDay,
      );

      expect(await log.wasSent(dueDayReminder), isFalse);
    });

    test('marking twice is harmless', () async {
      await log.markSent(reminder, DateTime.utc(2026, 12, 13, 8));
      await log.markSent(reminder, DateTime.utc(2026, 12, 13, 9));

      expect(await log.wasSent(reminder), isTrue);
    });
  }, skip: databaseSkipReason(config));
}
