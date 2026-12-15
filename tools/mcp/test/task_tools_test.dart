import 'package:kokonotsu_client/testing.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('adds a task to a project', () async {
    final fakeServer = FakeServer();
    fakeServer.addProject('Kokonotsu');
    final connection = await connectTo(fakeServer);

    final result = await callTool(connection, 'add_task', {
      'project': 'Kokonotsu',
      'title': 'Serveur MCP',
    });

    expect(resultJson(result), {
      'project': 'Kokonotsu',
      'task': {'id': '1', 'title': 'Serveur MCP', 'done': false},
    });
  });

  test('completes then reopens a task', () async {
    final fakeServer = FakeServer();
    final projectId = fakeServer.addProject('Kokonotsu');
    fakeServer.addTasksBlock(projectId, [
      {'id': '1', 'title': 'Serveur', 'done': false},
    ]);
    final connection = await connectTo(fakeServer);
    final arguments = {'project': 'Kokonotsu', 'task_id': '1'};

    final completed = await callTool(connection, 'complete_task', arguments);
    final reopened = await callTool(connection, 'reopen_task', arguments);

    expect(resultJson(completed), {
      'project': 'Kokonotsu',
      'task': {'id': '1', 'title': 'Serveur', 'done': true},
    });
    expect(resultJson(reopened), {
      'project': 'Kokonotsu',
      'task': {'id': '1', 'title': 'Serveur', 'done': false},
    });
  });

  test('reports an unknown task as a tool error', () async {
    final fakeServer = FakeServer();
    final projectId = fakeServer.addProject('Kokonotsu');
    fakeServer.addTasksBlock(projectId, []);
    final connection = await connectTo(fakeServer);

    final result = await callTool(connection, 'complete_task', {
      'project': 'Kokonotsu',
      'task_id': '9',
    });

    expect(result.isError, isTrue);
    expect(resultText(result), 'Aucune tâche 9 dans Kokonotsu.');
  });
}
