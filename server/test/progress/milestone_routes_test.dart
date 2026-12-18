import 'dart:io';

import 'package:test/test.dart';

import 'progress_test_server.dart';

Future<ProgressTestServer> serverWithMilestones() async {
  final server = ProgressTestServer();
  await server.addProject();
  await server.addBlock('milestones', {
    'milestones': [
      {'id': '1', 'title': 'Prototype', 'reached': false},
    ],
  });
  return server;
}

void main() {
  test('lists the milestones of a project', () async {
    final server = await serverWithMilestones();

    final response = await server.send(
      'GET',
      '/projects/$projectId/milestones',
    );

    expect(await readJson(response), {
      'milestones': [
        {'id': '1', 'title': 'Prototype', 'reached': false, 'target': null},
      ],
    });
  });

  test('adds a milestone and gives its address', () async {
    final server = ProgressTestServer();
    await server.addProject();

    final response = await server.send(
      'POST',
      '/projects/$projectId/milestones',
      body: {'title': 'Version 1', 'target': '2027-01-31'},
    );

    expect(response.statusCode, HttpStatus.created);
    expect(
      response.headers[HttpHeaders.locationHeader],
      '/projects/$projectId/milestones/1',
    );
    expect(await server.storedData('milestones'), {
      'milestones': [
        {
          'id': '1',
          'title': 'Version 1',
          'reached': false,
          'target': '2027-01-31',
        },
      ],
    });
  });

  test('reads one milestone', () async {
    final server = await serverWithMilestones();

    final response = await server.send(
      'GET',
      '/projects/$projectId/milestones/1',
    );

    expect((await readJson(response) as Map)['title'], 'Prototype');
  });

  test('reaches a milestone and removes its target', () async {
    final server = await serverWithMilestones();

    final response = await server.send(
      'PATCH',
      '/projects/$projectId/milestones/1',
      body: {'reached': true, 'target': null},
    );

    expect(await readJson(response), {
      'id': '1',
      'title': 'Prototype',
      'reached': true,
      'target': null,
    });
  });

  test('refuses an invalid target date', () async {
    final server = await serverWithMilestones();

    final response = await server.send(
      'PATCH',
      '/projects/$projectId/milestones/1',
      body: {'target': 'demain'},
    );

    expect(response.statusCode, HttpStatus.badRequest);
  });

  test('changing milestones of a project without any is not found', () async {
    final server = ProgressTestServer();
    await server.addProject();

    final response = await server.send(
      'PATCH',
      '/projects/$projectId/milestones/1',
      body: {'reached': true},
    );

    expect(response.statusCode, HttpStatus.notFound);
  });
}
