import 'dart:convert';
import 'dart:io';

import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:shelf/shelf.dart';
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
  return routes.router.call;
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
}
