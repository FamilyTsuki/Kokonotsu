import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';
import 'package:test/test.dart';

import '../notifications/fake_channel.dart';
import 'reminder_fixtures.dart';

const reminderHour = 8;

class CheckerSetup {
  CheckerSetup({bool channelFails = false})
    : channel = FakeChannel('ntfy', fails: channelFails);

  final projects = InMemoryProjectRepository();
  final blocks = InMemoryBlockRepository();
  final log = InMemoryReminderLog();
  final FakeChannel channel;
  late final notifier = Notifier([channel]);

  Future<void> addTask(String due) async {
    await projects.saveProject(buildProject('project-1', 'Kokonotsu'));
    await blocks.saveBlock(
      buildTasksBlock('block-1', 'project-1', [
        taskData('1', 'Écrire la CLI', due: due),
      ]),
    );
  }

  ReminderChecker checkerAt(DateTime time) {
    DateTime fixedNow() {
      return time;
    }

    return ReminderChecker(
      projectRepository: projects,
      blockRepository: blocks,
      reminderLog: log,
      notifier: notifier,
      now: fixedNow,
      reminderHour: reminderHour,
    );
  }
}

void main() {
  test('sends the reminders of the day once', () async {
    final setup = CheckerSetup();
    await setup.addTask('2026-12-13');
    final checker = setup.checkerAt(DateTime(2026, 12, 13, 9));

    final firstCount = await checker.check();
    final secondCount = await checker.check();

    expect(firstCount, 1);
    expect(secondCount, 0);
    expect(setup.channel.sent.single.title, 'Échéance aujourd\'hui');
  });

  test('waits for the reminder hour', () async {
    final setup = CheckerSetup();
    await setup.addTask('2026-12-13');

    final count = await setup.checkerAt(DateTime(2026, 12, 13, 7, 59)).check();

    expect(count, 0);
  });

  test('sends the day before then the due day', () async {
    final setup = CheckerSetup();
    await setup.addTask('2026-12-14');

    await setup.checkerAt(DateTime(2026, 12, 13, 9)).check();
    await setup.checkerAt(DateTime(2026, 12, 14, 9)).check();

    final titles = <String>[];
    for (final notification in setup.channel.sent) {
      titles.add(notification.title);
    }
    expect(titles, ['Échéance demain', 'Échéance aujourd\'hui']);
  });

  test('tries again later when every channel failed', () async {
    final setup = CheckerSetup(channelFails: true);
    await setup.addTask('2026-12-13');
    final checker = setup.checkerAt(DateTime(2026, 12, 13, 9));

    await checker.check();
    final reminder = findDueReminders(
      project: buildProject('project-1', 'Kokonotsu'),
      blocks: await setup.blocks.listActiveBlocks('project-1'),
      today: const DueDate(2026, 12, 13),
    ).single;

    expect(await setup.log.wasSent(reminder), isFalse);
  });
}
