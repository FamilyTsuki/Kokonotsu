import 'dart:io';

import 'package:test/test.dart';

import 'progress_test_server.dart';

void main() {
  test('writes an entry dated now and gives its address', () async {
    final server = ProgressTestServer();
    await server.addProject();

    final response = await server.send(
      'POST',
      '/projects/$projectId/journal',
      body: {'title': 'Synchro finie', 'text': 'Le widget suit.'},
    );

    expect(response.statusCode, HttpStatus.created);
    expect(
      response.headers[HttpHeaders.locationHeader],
      '/projects/$projectId/journal/1',
    );
    expect(await readJson(response), {
      'id': '1',
      'title': 'Synchro finie',
      'text': 'Le widget suit.',
      'written_at': fixedTime.toIso8601String(),
    });
  });

  test('lists the newest entries first', () async {
    final server = ProgressTestServer();
    await server.addProject();
    await server.addBlock('journal', {
      'entries': [
        {
          'id': '1',
          'title': 'Début',
          'text': '',
          'written_at': '2026-12-13T09:00:00.000Z',
        },
        {
          'id': '2',
          'title': 'Suite',
          'text': '',
          'written_at': '2026-12-14T08:00:00.000Z',
        },
      ],
    });

    final response = await server.send('GET', '/projects/$projectId/journal');

    final entries = (await readJson(response) as Map)['entries'] as List;
    expect((entries.first as Map)['title'], 'Suite');
    expect((entries.last as Map)['title'], 'Début');
  });

  test('reads one entry', () async {
    final server = ProgressTestServer();
    await server.addProject();
    await server.send(
      'POST',
      '/projects/$projectId/journal',
      body: {'title': 'Début'},
    );

    final response = await server.send('GET', '/projects/$projectId/journal/1');

    expect(await readJson(response), {
      'id': '1',
      'title': 'Début',
      'text': '',
      'written_at': fixedTime.toIso8601String(),
    });
  });

  test('an unknown entry is not found', () async {
    final server = ProgressTestServer();
    await server.addProject();

    final response = await server.send('GET', '/projects/$projectId/journal/3');

    expect(response.statusCode, HttpStatus.notFound);
  });
}
