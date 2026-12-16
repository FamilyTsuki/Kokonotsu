import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';
import 'package:test/test.dart';

import 'reminder_fixtures.dart';

const today = DueDate(2026, 12, 13);

List<ReminderKind> reminderKinds(List<Map<String, Object?>> tasks) {
  final reminders = findDueReminders(
    project: buildProject('project-1', 'Kokonotsu'),
    blocks: [buildTasksBlock('block-1', 'project-1', tasks)],
    today: today,
  );
  final kinds = <ReminderKind>[];
  for (final reminder in reminders) {
    kinds.add(reminder.kind);
  }
  return kinds;
}

void main() {
  test('reminds on the due day', () {
    final kinds = reminderKinds([taskData('1', 'CLI', due: '2026-12-13')]);

    expect(kinds, [ReminderKind.dueDay]);
  });

  test('reminds the day before', () {
    final kinds = reminderKinds([taskData('1', 'CLI', due: '2026-12-14')]);

    expect(kinds, [ReminderKind.dayBefore]);
  });

  test('ignores done tasks, later dates and tasks without due date', () {
    final kinds = reminderKinds([
      taskData('1', 'Faite', due: '2026-12-13', done: true),
      taskData('2', 'Plus tard', due: '2026-12-20'),
      taskData('3', 'En retard', due: '2026-12-01'),
      taskData('4', 'Sans date'),
    ]);

    expect(kinds, isEmpty);
  });

  test('the notification names the project and the task', () {
    final reminder = findDueReminders(
      project: buildProject('project-1', 'Kokonotsu'),
      blocks: [
        buildTasksBlock('block-1', 'project-1', [
          taskData('1', 'Écrire la CLI', due: '2026-12-14'),
        ]),
      ],
      today: today,
    ).single;

    final notification = reminder.toNotification();

    expect(notification.title, 'Échéance demain');
    expect(notification.message, 'Kokonotsu : Écrire la CLI (2026-12-14)');
  });
}
