import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:test/test.dart';

import 'support.dart';

FakeServer serverWithTasks() {
  final server = FakeServer();
  final projectId = server.addProject('Kokonotsu');
  server.addTasksBlock(projectId, [
    {'id': '1', 'title': 'CLI', 'done': false, 'due': null},
    {'id': '2', 'title': 'MCP', 'done': true, 'due': null},
  ]);
  return server;
}

void main() {
  test('renames a task', () async {
    final server = serverWithTasks();

    final change = await buildActions(server)
        .renameTask('Kokonotsu', '1', ' CLI koko ');

    expect(change.task.title, 'CLI koko');
    final projectId = server.projects.single['id']! as String;
    expect((storedTasks(server, projectId).first as Map)['title'], 'CLI koko');
  });

  test('refuses an empty title', () async {
    final renaming = buildActions(serverWithTasks())
        .renameTask('Kokonotsu', '1', '  ');

    await expectLater(renaming, throwsA(isA<ActionException>()));
  });

  test('removes a task and gives it back', () async {
    final server = serverWithTasks();

    final change = await buildActions(server).removeTask('Kokonotsu', '2');

    expect(change.task.title, 'MCP');
    final projectId = server.projects.single['id']! as String;
    expect(storedTasks(server, projectId), hasLength(1));
  });

  test('explains that the task does not exist', () async {
    final removing = buildActions(serverWithTasks())
        .removeTask('Kokonotsu', '9');

    await expectLater(
      removing,
      throwsA(
        isA<ActionException>().having(
          (error) => error.message,
          'message',
          'Aucune tâche 9 dans Kokonotsu.',
        ),
      ),
    );
  });
}
