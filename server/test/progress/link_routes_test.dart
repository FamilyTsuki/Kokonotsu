import 'dart:io';

import 'package:test/test.dart';

import 'progress_test_server.dart';

void main() {
  test('adds a link and gives its address', () async {
    final server = ProgressTestServer();
    await server.addProject();

    final response = await server.send(
      'POST',
      '/projects/$projectId/links',
      body: {'title': 'Dépôt', 'url': 'github.com/kokonotsu'},
    );

    expect(response.statusCode, HttpStatus.created);
    expect(
      response.headers[HttpHeaders.locationHeader],
      '/projects/$projectId/links/1',
    );
    expect(await readJson(response), {
      'id': '1',
      'title': 'Dépôt',
      'url': 'https://github.com/kokonotsu',
    });
  });

  test('lists the links in the order they were added', () async {
    final server = ProgressTestServer();
    await server.addProject();
    await server.addBlock('links', {
      'links': [
        {'id': '1', 'title': 'Dépôt', 'url': 'https://github.com'},
        {'id': '2', 'title': 'Doc', 'url': 'https://dart.dev'},
      ],
    });

    final response = await server.send('GET', '/projects/$projectId/links');

    final links = (await readJson(response) as Map)['links'] as List;
    expect((links.first as Map)['title'], 'Dépôt');
    expect((links.last as Map)['title'], 'Doc');
  });

  test('refuses an address without a host', () async {
    final server = ProgressTestServer();
    await server.addProject();

    final response = await server.send(
      'POST',
      '/projects/$projectId/links',
      body: {'title': 'Rien', 'url': 'https://'},
    );

    expect(response.statusCode, HttpStatus.badRequest);
  });

  test('deletes a link', () async {
    final server = ProgressTestServer();
    await server.addProject();
    await server.addBlock('links', {
      'links': [
        {'id': '1', 'title': 'Dépôt', 'url': 'https://github.com'},
      ],
    });

    final response = await server.send(
      'DELETE',
      '/projects/$projectId/links/1',
    );

    expect(response.statusCode, HttpStatus.noContent);
    expect(await server.storedData('links'), {'links': <Object?>[]});
  });

  test('answers 404 for an unknown link', () async {
    final server = ProgressTestServer();
    await server.addProject();

    final response = await server.send(
      'DELETE',
      '/projects/$projectId/links/7',
    );

    expect(response.statusCode, HttpStatus.notFound);
  });
}
