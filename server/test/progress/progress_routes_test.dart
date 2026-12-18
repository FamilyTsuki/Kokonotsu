import 'dart:io';

import 'package:test/test.dart';

import 'progress_test_server.dart';

void main() {
  test('gives the progress of a project and of each block', () async {
    final server = ProgressTestServer();
    await server.addProject();
    await server.addBlock('tasks', {
      'tasks': [
        {'id': '1', 'title': 'Serveur', 'done': true},
        {'id': '2', 'title': 'App', 'done': false},
      ],
    });
    await server.addBlock('journal', {'entries': []});

    final response = await server.send('GET', '/projects/$projectId/progress');

    expect(response.statusCode, HttpStatus.ok);
    expect(await readJson(response), {
      'project_id': projectId,
      'progress_percent': 50,
      'blocks': [
        {'id': 'block-1', 'type': 'tasks', 'progress_percent': 50},
        {'id': 'block-2', 'type': 'journal', 'progress_percent': null},
      ],
    });
  });

  test('a project without blocks has no progress', () async {
    final server = ProgressTestServer();
    await server.addProject();

    final response = await server.send('GET', '/projects/$projectId/progress');

    final body = await readJson(response) as Map;
    expect(body['progress_percent'], isNull);
  });

  test('an unknown project is not found', () async {
    final server = ProgressTestServer();

    final response = await server.send('GET', '/projects/unknown/progress');

    expect(response.statusCode, HttpStatus.notFound);
    expect(await readJson(response), {
      'error': 'Project "unknown" does not exist.',
    });
  });
}
