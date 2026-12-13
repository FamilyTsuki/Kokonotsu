import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('adding a task creates the tasks block when needed', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');

    final change = await buildActions(server).addTask('Kokonotsu', 'CLI');

    expect(change.task.id, '1');
    expect(storedTasks(server, projectId), [
      {'id': '1', 'title': 'CLI', 'done': false},
    ]);
  });

  test('marks a task as done then as not done', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addTasksBlock(projectId, [
      {'id': '1', 'title': 'Serveur', 'done': false},
    ]);
    final actions = buildActions(server);

    final doneChange = await actions.setTaskDone('Kokonotsu', '1', done: true);
    final doneTasks = List.of(storedTasks(server, projectId));
    await actions.setTaskDone('Kokonotsu', '1', done: false);

    expect(doneChange.task.done, isTrue);
    expect(doneTasks, [
      {'id': '1', 'title': 'Serveur', 'done': true},
    ]);
    expect(storedTasks(server, projectId), [
      {'id': '1', 'title': 'Serveur', 'done': false},
    ]);
  });

  test('fails on an unknown task', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addTasksBlock(projectId, []);

    await expectLater(
      buildActions(server).setTaskDone('Kokonotsu', '9', done: true),
      throwsA(isA<ActionException>()),
    );
  });

  test('fails when the project has no tasks', () async {
    final server = FakeServer();
    server.addProject('Kokonotsu');

    await expectLater(
      buildActions(server).setTaskDone('Kokonotsu', '1', done: true),
      throwsA(isA<ActionException>()),
    );
  });

  test('adds a task with a due date', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');

    await buildActions(server)
        .addTask('Kokonotsu', 'CLI', due: const DueDate(2026, 12, 20));

    expect(storedTasks(server, projectId), [
      {'id': '1', 'title': 'CLI', 'done': false, 'due': '2026-12-20'},
    ]);
  });

  test('sets then removes the due date of a task', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addTasksBlock(projectId, [
      {'id': '1', 'title': 'CLI', 'done': false},
    ]);
    final actions = buildActions(server);

    final change = await actions.setTaskDue(
      'Kokonotsu',
      '1',
      const DueDate(2026, 12, 20),
    );
    final dueTasks = List.of(storedTasks(server, projectId));
    await actions.setTaskDue('Kokonotsu', '1', null);

    expect(change.task.due, const DueDate(2026, 12, 20));
    expect(dueTasks, [
      {'id': '1', 'title': 'CLI', 'done': false, 'due': '2026-12-20'},
    ]);
    expect(storedTasks(server, projectId), [
      {'id': '1', 'title': 'CLI', 'done': false},
    ]);
  });
}
