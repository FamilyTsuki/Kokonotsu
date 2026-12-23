import 'dart:convert';
import 'dart:io';

import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:test/test.dart';

const baseUrl = 'http://localhost';
final fixedTime = DateTime.utc(2026, 12, 12, 10);

Handler buildTestHandler() {
  var nextIdNumber = 0;

  String generateTestId() {
    nextIdNumber += 1;
    return 'project-$nextIdNumber';
  }

  DateTime fixedNow() {
    return fixedTime;
  }

  final routes = ProjectRoutes(
    repository: InMemoryProjectRepository(),
    generateId: generateTestId,
    now: fixedNow,
  );
  final router = Router();
  routes.register(router);
  return router.call;
}

Future<Response> send(
  Handler handler,
  String method,
  String path, {
  Object? body,
}) async {
  String? encodedBody;
  if (body != null) {
    encodedBody = jsonEncode(body);
  }
  return handler(
    Request(method, Uri.parse('$baseUrl$path'), body: encodedBody),
  );
}

Future<Object?> readJson(Response response) async {
  return jsonDecode(await response.readAsString());
}

void main() {
  test('creates a project', () async {
    final handler = buildTestHandler();

    final response = await send(
      handler,
      'POST',
      '/projects',
      body: {'name': 'Kokonotsu'},
    );

    expect(response.statusCode, HttpStatus.created);
    final project = await readJson(response) as Map;
    expect(project['id'], 'project-1');
    expect(project['name'], 'Kokonotsu');
    expect(project['created_at'], fixedTime.toIso8601String());
  });

  test('rejects a project without a name', () async {
    final handler = buildTestHandler();

    final response = await send(
      handler,
      'POST',
      '/projects',
      body: {'name': '  '},
    );

    expect(response.statusCode, HttpStatus.badRequest);
  });

  test('rejects a body that is not a json object', () async {
    final handler = buildTestHandler();
    final request = Request(
      'POST',
      Uri.parse('$baseUrl/projects'),
      body: 'not json',
    );

    final response = await handler(request);

    expect(response.statusCode, HttpStatus.badRequest);
  });

  test('lists created projects', () async {
    final handler = buildTestHandler();
    await send(handler, 'POST', '/projects', body: {'name': 'Kokonotsu'});
    await send(handler, 'POST', '/projects', body: {'name': 'Site perso'});

    final response = await send(handler, 'GET', '/projects');

    expect(response.statusCode, HttpStatus.ok);
    final projects = await readJson(response) as List;
    expect(projects, hasLength(2));
  });

  test('returns a project by its id', () async {
    final handler = buildTestHandler();
    await send(handler, 'POST', '/projects', body: {'name': 'Kokonotsu'});

    final response = await send(handler, 'GET', '/projects/project-1');

    expect(response.statusCode, HttpStatus.ok);
    final project = await readJson(response) as Map;
    expect(project['name'], 'Kokonotsu');
  });

  test('an unknown project returns 404', () async {
    final handler = buildTestHandler();

    final response = await send(handler, 'GET', '/projects/unknown');

    expect(response.statusCode, HttpStatus.notFound);
  });

  test('a deleted project is no longer listed nor found', () async {
    final handler = buildTestHandler();
    await send(handler, 'POST', '/projects', body: {'name': 'Kokonotsu'});

    final deleteResponse = await send(handler, 'DELETE', '/projects/project-1');
    final listResponse = await send(handler, 'GET', '/projects');
    final getResponse = await send(handler, 'GET', '/projects/project-1');

    expect(deleteResponse.statusCode, HttpStatus.noContent);
    expect(await readJson(listResponse), isEmpty);
    expect(getResponse.statusCode, HttpStatus.notFound);
  });

  test('renames a project', () async {
    final handler = buildTestHandler();
    await send(handler, 'POST', '/projects', body: {'name': 'Kokonotsu'});

    final response = await send(
      handler,
      'PATCH',
      '/projects/project-1',
      body: {'name': '  Kokonotsu 2  '},
    );
    final getResponse = await send(handler, 'GET', '/projects/project-1');

    expect(response.statusCode, HttpStatus.ok);
    final project = await readJson(getResponse) as Map;
    expect(project['name'], 'Kokonotsu 2');
    expect(project['name_updated_at'], fixedTime.toIso8601String());
  });

  test('rejects an empty new name', () async {
    final handler = buildTestHandler();
    await send(handler, 'POST', '/projects', body: {'name': 'Kokonotsu'});

    final response = await send(
      handler,
      'PATCH',
      '/projects/project-1',
      body: {'name': ' '},
    );

    expect(response.statusCode, HttpStatus.badRequest);
  });

  test('renaming an unknown project returns 404', () async {
    final handler = buildTestHandler();

    final response = await send(
      handler,
      'PATCH',
      '/projects/unknown',
      body: {'name': 'Kokonotsu'},
    );

    expect(response.statusCode, HttpStatus.notFound);
  });

  test('creates a project with a description', () async {
    final handler = buildTestHandler();

    final response = await send(
      handler,
      'POST',
      '/projects',
      body: {'name': 'Kokonotsu', 'description': '  Suivi  '},
    );

    expect(response.statusCode, HttpStatus.created);
    final project = await readJson(response) as Map;
    expect(project['description'], 'Suivi');
  });

  test('patch with only a description keeps the name', () async {
    final handler = buildTestHandler();
    await send(handler, 'POST', '/projects', body: {'name': 'Kokonotsu'});

    final response = await send(
      handler,
      'PATCH',
      '/projects/project-1',
      body: {'description': 'Suivi de projets'},
    );

    expect(response.statusCode, HttpStatus.ok);
    final project = await readJson(response) as Map;
    expect(project['name'], 'Kokonotsu');
    expect(project['description'], 'Suivi de projets');
  });

  test('patch with an empty description clears it', () async {
    final handler = buildTestHandler();
    await send(
      handler,
      'POST',
      '/projects',
      body: {'name': 'Kokonotsu', 'description': 'Suivi'},
    );

    final response = await send(
      handler,
      'PATCH',
      '/projects/project-1',
      body: {'description': ''},
    );

    expect(response.statusCode, HttpStatus.ok);
    final project = await readJson(response) as Map;
    expect(project['description'], '');
  });

  test('patch without name nor description is refused', () async {
    final handler = buildTestHandler();
    await send(handler, 'POST', '/projects', body: {'name': 'Kokonotsu'});

    final response = await send(
      handler,
      'PATCH',
      '/projects/project-1',
      body: <String, Object?>{},
    );

    expect(response.statusCode, HttpStatus.badRequest);
    final error = await readJson(response) as Map;
    expect(error['error'], 'Body must contain "name" or "description".');
  });

  test('refuses a description that is not a string', () async {
    final handler = buildTestHandler();
    await send(handler, 'POST', '/projects', body: {'name': 'Kokonotsu'});

    final response = await send(
      handler,
      'PATCH',
      '/projects/project-1',
      body: {'description': 12},
    );

    expect(response.statusCode, HttpStatus.badRequest);
  });

  test('refuses a description longer than the limit', () async {
    final handler = buildTestHandler();
    await send(handler, 'POST', '/projects', body: {'name': 'Kokonotsu'});

    final response = await send(
      handler,
      'PATCH',
      '/projects/project-1',
      body: {'description': 'a' * (maxProjectDescriptionLength + 1)},
    );

    expect(response.statusCode, HttpStatus.badRequest);
    final error = await readJson(response) as Map;
    expect(error['error'], 'Description must be at most 2000 characters.');
  });
}
