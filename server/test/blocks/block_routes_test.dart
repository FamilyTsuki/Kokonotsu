import 'dart:convert';
import 'dart:io';

import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:test/test.dart';

const baseUrl = 'http://localhost';
const projectId = 'project-1';
final fixedTime = DateTime.utc(2026, 12, 13, 10);

class CounterBlockType implements BlockType {
  @override
  String get id {
    return 'counter';
  }

  @override
  String get displayName {
    return 'Counter';
  }

  @override
  int get schemaVersion {
    return 1;
  }

  @override
  Map<String, Object?> createInitialData() {
    return {'count': 0};
  }

  @override
  String? findDataError(Map<String, Object?> data) {
    if (data['count'] is! int) {
      return 'Field "count" must be an integer.';
    }
    return null;
  }

  @override
  double? computeProgress(Map<String, Object?> data) {
    return null;
  }
}

Future<Handler> buildTestHandler() async {
  final projectRepository = InMemoryProjectRepository();
  await projectRepository.saveProject(
    Project(
      id: projectId,
      name: 'Kokonotsu',
      createdAt: fixedTime,
      updatedAt: fixedTime,
    ),
  );

  final registry = BlockRegistry();
  registry.register(CounterBlockType());

  var nextIdNumber = 0;

  String generateTestId() {
    nextIdNumber += 1;
    return 'block-$nextIdNumber';
  }

  DateTime fixedNow() {
    return fixedTime;
  }

  final router = Router();
  BlockRoutes(
    projectRepository: projectRepository,
    blockRepository: InMemoryBlockRepository(),
    registry: registry,
    generateId: generateTestId,
    now: fixedNow,
  ).register(router);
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

Future<void> createCounter(Handler handler) async {
  await send(
    handler,
    'POST',
    '/projects/$projectId/blocks',
    body: {'type': 'counter'},
  );
}

void main() {
  test('creates a block with the initial data of its type', () async {
    final handler = await buildTestHandler();

    final response = await send(
      handler,
      'POST',
      '/projects/$projectId/blocks',
      body: {'type': 'counter'},
    );

    expect(response.statusCode, HttpStatus.created);
    final block = await readJson(response) as Map;
    expect(block['type'], 'counter');
    expect(block['data'], {'count': 0});
    expect(block['position'], 0);
  });

  test('a new block goes after the existing ones', () async {
    final handler = await buildTestHandler();
    await createCounter(handler);

    final response = await send(
      handler,
      'POST',
      '/projects/$projectId/blocks',
      body: {'type': 'counter'},
    );

    final block = await readJson(response) as Map;
    expect(block['position'], 1);
  });

  test('rejects an unknown block type', () async {
    final handler = await buildTestHandler();

    final response = await send(
      handler,
      'POST',
      '/projects/$projectId/blocks',
      body: {'type': 'unknown'},
    );

    expect(response.statusCode, HttpStatus.badRequest);
  });

  test('a block cannot be added to an unknown project', () async {
    final handler = await buildTestHandler();

    final response = await send(
      handler,
      'POST',
      '/projects/unknown/blocks',
      body: {'type': 'counter'},
    );

    expect(response.statusCode, HttpStatus.notFound);
  });

  test('lists the blocks of a project', () async {
    final handler = await buildTestHandler();
    await createCounter(handler);
    await createCounter(handler);

    final response = await send(handler, 'GET', '/projects/$projectId/blocks');

    expect(response.statusCode, HttpStatus.ok);
    expect(await readJson(response), hasLength(2));
  });

  test('updates the data and the position of a block', () async {
    final handler = await buildTestHandler();
    await createCounter(handler);

    final response = await send(
      handler,
      'PATCH',
      '/blocks/block-1',
      body: {
        'data': {'count': 5},
        'position': 3,
      },
    );

    expect(response.statusCode, HttpStatus.ok);
    final block = await readJson(response) as Map;
    expect(block['data'], {'count': 5});
    expect(block['position'], 3);
  });

  test('rejects data that is not an object', () async {
    final handler = await buildTestHandler();
    await createCounter(handler);

    final response = await send(
      handler,
      'PATCH',
      '/blocks/block-1',
      body: {'data': 5},
    );

    expect(response.statusCode, HttpStatus.badRequest);
  });

  test('rejects data refused by the block type', () async {
    final handler = await buildTestHandler();
    await createCounter(handler);

    final response = await send(
      handler,
      'PATCH',
      '/blocks/block-1',
      body: {
        'data': {'count': 'five'},
      },
    );

    expect(response.statusCode, HttpStatus.badRequest);
    final body = await readJson(response) as Map;
    expect(body['error'], 'Field "count" must be an integer.');
  });

  test('rejects a negative position', () async {
    final handler = await buildTestHandler();
    await createCounter(handler);

    final response = await send(
      handler,
      'PATCH',
      '/blocks/block-1',
      body: {'position': -1},
    );

    expect(response.statusCode, HttpStatus.badRequest);
  });

  test('a deleted block is no longer listed nor updatable', () async {
    final handler = await buildTestHandler();
    await createCounter(handler);

    final deleteResponse = await send(handler, 'DELETE', '/blocks/block-1');
    final listResponse = await send(
      handler,
      'GET',
      '/projects/$projectId/blocks',
    );
    final updateResponse = await send(
      handler,
      'PATCH',
      '/blocks/block-1',
      body: {'position': 0},
    );

    expect(deleteResponse.statusCode, HttpStatus.noContent);
    expect(await readJson(listResponse), isEmpty);
    expect(updateResponse.statusCode, HttpStatus.notFound);
  });
}
