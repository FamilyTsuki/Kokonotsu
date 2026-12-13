import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_client/testing.dart';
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
}
