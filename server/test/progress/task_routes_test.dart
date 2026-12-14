import 'dart:io';

import 'package:test/test.dart';

import 'progress_test_server.dart';

Future<ProgressTestServer> serverWithTasks() async {
  final server = ProgressTestServer();
  await server.addProject();
  await server.addBlock('tasks', {
    'tasks': [
      {'id': '1', 'title': 'Serveur', 'done': false},
    ],
  });
  return server;
}

void main() {
  test('lists the tasks of a project', () async {
    final server = await serverWithTasks();

    final response = await server.send('GET', '/projects/$projectId/tasks');

    expect(response.statusCode, HttpStatus.ok);
    expect(await readJson(response), {
      'tasks': [
        {'id': '1', 'title': 'Serveur', 'done': false, 'due': null},
      ],
    });
  });

  test('a project without tasks block has no tasks', () async {
    final server = ProgressTestServer();
    await server.addProject();

    final response = await server.send('GET', '/projects/$projectId/tasks');

    expect(await readJson(response), {'tasks': <Object?>[]});
  });

  test('adds a task and gives its address', () async {
    final server = ProgressTestServer();
    await server.addProject();

    final response = await server.send(
      'POST',
      '/projects/$projectId/tasks',
      body: {'title': 'CLI', 'due': '2026-12-20'},
    );

    expect(response.statusCode, HttpStatus.created);
    expect(
      response.headers[HttpHeaders.locationHeader],
      '/projects/$projectId/tasks/1',
    );
    expect(await readJson(response), {
      'id': '1',
      'title': 'CLI',
      'done': false,
      'due': '2026-12-20',
    });
    expect(await server.storedData('tasks'), {
      'tasks': [
        {'id': '1', 'title': 'CLI', 'done': false, 'due': '2026-12-20'},
      ],
    });
  });

  test('refuses a task without title', () async {
    final server = await serverWithTasks();

    final response = await server.send(
      'POST',
      '/projects/$projectId/tasks',
      body: {'due': '2026-12-20'},
    );

    expect(response.statusCode, HttpStatus.badRequest);
  });

  test('reads one task', () async {
    final server = await serverWithTasks();

    final response = await server.send('GET', '/projects/$projectId/tasks/1');

    expect((await readJson(response) as Map)['title'], 'Serveur');
  });

  test('checks a task and gives it a due date', () async {
    final server = await serverWithTasks();

    final response = await server.send(
      'PATCH',
      '/projects/$projectId/tasks/1',
      body: {'done': true, 'due': '2026-12-20'},
    );

    expect(response.statusCode, HttpStatus.ok);
    expect(await readJson(response), {
      'id': '1',
      'title': 'Serveur',
      'done': true,
      'due': '2026-12-20',
    });
  });

  test('a null due date removes it', () async {
    final server = await serverWithTasks();
    await server.send(
      'PATCH',
      '/projects/$projectId/tasks/1',
      body: {'due': '2026-12-20'},
    );

    final response = await server.send(
      'PATCH',
      '/projects/$projectId/tasks/1',
      body: {'due': null},
    );

    expect((await readJson(response) as Map)['due'], isNull);
  });

  test('refuses a change without any known field', () async {
    final server = await serverWithTasks();

    final response = await server.send(
      'PATCH',
      '/projects/$projectId/tasks/1',
      body: {'priority': 'haute'},
    );

    expect(response.statusCode, HttpStatus.badRequest);
  });

  test('an unknown task is not found', () async {
    final server = await serverWithTasks();

    final response = await server.send(
      'PATCH',
      '/projects/$projectId/tasks/9',
      body: {'done': true},
    );

    expect(response.statusCode, HttpStatus.notFound);
    expect(await readJson(response), {'error': 'Task "9" does not exist.'});
  });

  test('renames a task', () async {
    final server = await serverWithTasks();

    final response = await server.send(
      'PATCH',
      '/projects/$projectId/tasks/1',
      body: {'title': 'Serveur en ligne'},
    );

    expect(response.statusCode, HttpStatus.ok);
    expect((await readJson(response) as Map)['title'], 'Serveur en ligne');
  });

  test('refuses an empty title', () async {
    final server = await serverWithTasks();

    final response = await server.send(
      'PATCH',
      '/projects/$projectId/tasks/1',
      body: {'title': ' '},
    );

    expect(response.statusCode, HttpStatus.badRequest);
  });

  test('deletes a task', () async {
    final server = await serverWithTasks();

    final response = await server.send(
      'DELETE',
      '/projects/$projectId/tasks/1',
    );

    expect(response.statusCode, HttpStatus.noContent);
    expect(await server.storedData('tasks'), {'tasks': <Object?>[]});
  });

  test('deleting an unknown task answers 404', () async {
    final server = await serverWithTasks();

    final response = await server.send(
      'DELETE',
      '/projects/$projectId/tasks/9',
    );

    expect(response.statusCode, HttpStatus.notFound);
  });
}
