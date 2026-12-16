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
      'task': {'id': '1', 'title': 'Serveur MCP', 'done': false, 'due': null},
    });
  });

  test('completes then reopens a task', () async {
    final fakeServer = FakeServer();
    final projectId = fakeServer.addProject('Kokonotsu');
    fakeServer.addTasksBlock(projectId, [
      {'id': '1', 'title': 'Serveur', 'done': false, 'due': null},
    ]);
    final connection = await connectTo(fakeServer);
    final arguments = {'project': 'Kokonotsu', 'task_id': '1'};

    final completed = await callTool(connection, 'complete_task', arguments);
    final reopened = await callTool(connection, 'reopen_task', arguments);

    expect(resultJson(completed), {
      'project': 'Kokonotsu',
      'task': {'id': '1', 'title': 'Serveur', 'done': true, 'due': null},
    });
    expect(resultJson(reopened), {
      'project': 'Kokonotsu',
      'task': {'id': '1', 'title': 'Serveur', 'done': false, 'due': null},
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

  test('adds a task with a due date', () async {
    final fakeServer = FakeServer();
    fakeServer.addProject('Kokonotsu');
    final connection = await connectTo(fakeServer);

    final result = await callTool(connection, 'add_task', {
      'project': 'Kokonotsu',
      'title': 'Serveur MCP',
      'due': '2026-12-20',
    });

    expect((resultJson(result) as Map)['task'], {
      'id': '1',
      'title': 'Serveur MCP',
      'done': false,
      'due': '2026-12-20',
    });
  });

  test('sets then removes a due date', () async {
    final fakeServer = FakeServer();
    final projectId = fakeServer.addProject('Kokonotsu');
    fakeServer.addTasksBlock(projectId, [
      {'id': '1', 'title': 'Serveur', 'done': false},
    ]);
    final connection = await connectTo(fakeServer);

    final setResult = await callTool(connection, 'set_task_due', {
      'project': 'Kokonotsu',
      'task_id': '1',
      'due': '2026-12-20',
    });
    final clearResult = await callTool(connection, 'set_task_due', {
      'project': 'Kokonotsu',
      'task_id': '1',
      'due': '',
    });

    expect(
      ((resultJson(setResult) as Map)['task'] as Map)['due'],
      '2026-12-20',
    );
    expect(((resultJson(clearResult) as Map)['task'] as Map)['due'], isNull);
  });

  test('reports a badly written date as a tool error', () async {
    final fakeServer = FakeServer();
    fakeServer.addProject('Kokonotsu');
    final connection = await connectTo(fakeServer);

    final result = await callTool(connection, 'add_task', {
      'project': 'Kokonotsu',
      'title': 'Serveur MCP',
      'due': 'demain',
    });

    expect(result.isError, isTrue);
  });
}
