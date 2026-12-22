import 'dart:convert';
import 'dart:io';

import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:test/test.dart';

final monday = DateTime.utc(2026, 12, 14, 9);
final tuesday = DateTime.utc(2026, 12, 15, 9);

/// Le serveur de synchronisation et ses stockages en mémoire.
class SyncServer {
  SyncServer() {
    final registry = BlockRegistry();
    registry.register(const TasksBlockType());
    final router = Router();
    final changes = IncomingChanges(
      projectRepository: projects,
      blockRepository: blocks,
      noteRepository: _LegacyNotes(),
      registry: registry,
    );
    SyncRoutes((exchange) => exchange(changes)).register(router);
    handler = router.call;
  }

  final _counter = ChangeCounter();
  late final projects = InMemoryProjectRepository(changeCounter: _counter);
  late final blocks = InMemoryBlockRepository(changeCounter: _counter);
  late final Handler handler;

  Future<Response> sync(Object? body) {
    return Future.value(
      handler(
        Request(
          'POST',
          Uri.parse('http://localhost/sync'),
          body: jsonEncode(body),
        ),
      ),
    );
  }
}

Project buildProject(String name, DateTime changedAt) {
  return Project(
    id: 'project-1',
    name: name,
    createdAt: monday,
    updatedAt: changedAt,
    nameUpdatedAt: changedAt,
  );
}

Block buildTasksBlock(String projectId) {
  return Block(
    id: 'block-1',
    projectId: projectId,
    type: 'tasks',
    position: 0,
    schemaVersion: 1,
    data: {'tasks': []},
    updatedAt: monday,
  );
}

Map<String, Object?> request({
  int since = 0,
  List<Project> projects = const [],
  List<Block> blocks = const [],
}) {
  final projectsJson = <Object?>[];
  for (final project in projects) {
    projectsJson.add(project.toJson());
  }
  final blocksJson = <Object?>[];
  for (final block in blocks) {
    blocksJson.add(block.toJson());
  }
  return {'since': since, 'projects': projectsJson, 'blocks': blocksJson};
}

Future<Map<String, Object?>> readBody(Response response) async {
  return jsonDecode(await response.readAsString()) as Map<String, Object?>;
}

void main() {
  test('stores what a device created and sends it back', () async {
    final server = SyncServer();

    final response = await server.sync(
      request(
        projects: [buildProject('Kokonotsu', monday)],
        blocks: [buildTasksBlock('project-1')],
      ),
    );
    final body = await readBody(response);

    expect(response.statusCode, HttpStatus.ok);
    expect((await server.projects.findProject('project-1'))?.name, 'Kokonotsu');
    expect(await server.blocks.findBlock('block-1'), isNotNull);
    expect(body['projects'], hasLength(1));
    expect(body['blocks'], hasLength(1));
    expect(body['change_number'], greaterThan(0));
  });

  test('only sends what changed after the given number', () async {
    final server = SyncServer();
    final first = await readBody(
      await server.sync(request(projects: [buildProject('Koko', monday)])),
    );

    final second = await readBody(
      await server.sync(request(since: first['change_number'] as int)),
    );

    expect(second['projects'], isEmpty);
    expect(second['blocks'], isEmpty);
    expect(second['change_number'], first['change_number']);
  });

  test('keeps the most recent name and sends it back', () async {
    final server = SyncServer();
    await server.projects.saveProject(buildProject('Kokonotsu', tuesday));

    final body = await readBody(
      await server.sync(request(projects: [buildProject('Koko', monday)])),
    );

    final projects = body['projects'] as List;
    expect((projects.single as Map)['name'], 'Kokonotsu');
    expect((await server.projects.findProject('project-1'))?.name, 'Kokonotsu');
  });

  test('rejects invalid block data without storing anything', () async {
    final server = SyncServer();
    final block = buildTasksBlock('project-1').withData({'tasks': 3}, monday);

    final response = await server.sync(
      request(projects: [buildProject('Kokonotsu', monday)], blocks: [block]),
    );

    expect(response.statusCode, HttpStatus.badRequest);
    expect(
      (await readBody(response))['error'],
      'Block "block-1": Field "tasks" must be a list.',
    );
    expect(await server.projects.findProject('project-1'), isNull);
  });

  test('rejects a block of an unknown project', () async {
    final server = SyncServer();

    final response = await server.sync(
      request(blocks: [buildTasksBlock('project-9')]),
    );

    expect(response.statusCode, HttpStatus.badRequest);
  });

  test('rejects a malformed request', () async {
    final server = SyncServer();

    final response = await server.sync({'projects': <Object?>[]});

    expect(response.statusCode, HttpStatus.badRequest);
  });
}

class _LegacyNotes implements NoteRepository {
  @override
  Future<Note?> findNote(String id) => throw UnsupportedError('Legacy sync');

  @override
  Future<void> saveNote(Note note) => throw UnsupportedError('Legacy sync');

  @override
  Future<Changes<Note>> listNotesChangedSince(int number) =>
      throw UnsupportedError('Legacy sync');
}
