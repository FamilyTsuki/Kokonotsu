import 'package:kokonotsu_client/testing.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('offers all the tools', () async {
    final connection = await connectTo(FakeServer());

    final result = await connection.listTools();

    final names = <String>[];
    for (final tool in result.tools) {
      names.add(tool.name);
    }
    expect(
      names,
      unorderedEquals([
        'list_projects',
        'get_project',
        'create_project',
        'add_task',
        'complete_task',
        'reopen_task',
        'notify',
      ]),
    );
  });

  test('lists projects with their progress', () async {
    final fakeServer = FakeServer();
    final projectId = fakeServer.addProject('Kokonotsu');
    fakeServer.addTasksBlock(projectId, [
      {'id': '1', 'title': 'Serveur', 'done': true},
      {'id': '2', 'title': 'MCP', 'done': false},
    ]);
    final connection = await connectTo(fakeServer);

    final result = await callTool(connection, 'list_projects');

    expect(resultJson(result), [
      {'id': projectId, 'name': 'Kokonotsu', 'progress_percent': 50},
    ]);
  });

  test('gives the tasks of a project', () async {
    final fakeServer = FakeServer();
    final projectId = fakeServer.addProject('Kokonotsu');
    fakeServer.addTasksBlock(projectId, [
      {'id': '1', 'title': 'Serveur', 'done': true},
    ]);
    final connection = await connectTo(fakeServer);

    final result = await callTool(connection, 'get_project', {
      'project': 'kokonotsu',
    });

    expect(resultJson(result), {
      'id': projectId,
      'name': 'Kokonotsu',
      'progress_percent': 100,
      'tasks': [
        {'id': '1', 'title': 'Serveur', 'done': true},
      ],
    });
  });

  test('creates a project', () async {
    final fakeServer = FakeServer();
    final connection = await connectTo(fakeServer);

    await callTool(connection, 'create_project', {'name': 'Essai'});

    expect(fakeServer.projects.single['name'], 'Essai');
  });

  test('reports an unknown project as a tool error', () async {
    final connection = await connectTo(FakeServer());

    final result = await callTool(connection, 'get_project', {
      'project': 'Inconnu',
    });

    expect(result.isError, isTrue);
    expect(resultText(result), 'Aucun projet « Inconnu ».');
  });
}
