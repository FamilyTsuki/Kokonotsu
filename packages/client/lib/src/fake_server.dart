import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _initialDataByType = <String, Map<String, Object?>>{
  'tasks': {'tasks': <Object?>[]},
  'milestones': {'milestones': <Object?>[]},
};

/// Faux serveur en mémoire qui répond comme l'API Kokonotsu.
class FakeServer {
  final List<Map<String, Object?>> projects = [];
  final Map<String, List<Map<String, Object?>>> blocksByProject = {};
  final List<Map<String, Object?>> notifications = [];
  var _nextId = 0;

  MockClient get client {
    return MockClient(_handle);
  }

  String addProject(String name) {
    final id = _newId();
    projects.add({
      'id': id,
      'name': name,
      'created_at': '2026-12-13T10:00:00.000Z',
      'updated_at': '2026-12-13T10:00:00.000Z',
      'deleted_at': null,
    });
    blocksByProject[id] = [];
    return id;
  }

  String addTasksBlock(String projectId, List<Map<String, Object?>> tasks) {
    return addBlock(projectId, 'tasks', {'tasks': tasks});
  }

  String addMilestonesBlock(
    String projectId,
    List<Map<String, Object?>> milestones,
  ) {
    return addBlock(projectId, 'milestones', {'milestones': milestones});
  }

  String addBlock(String projectId, String type, Map<String, Object?> data) {
    final id = _newId();
    blocksByProject[projectId]!.add({
      'id': id,
      'project_id': projectId,
      'type': type,
      'position': blocksByProject[projectId]!.length,
      'schema_version': 1,
      'data': data,
      'updated_at': '2026-12-13T10:00:00.000Z',
      'deleted_at': null,
    });
    return id;
  }

  String _newId() {
    _nextId += 1;
    return 'id-$_nextId';
  }

  Future<http.Response> _handle(http.Request request) async {
    final segments = request.url.pathSegments;
    if (request.method == 'GET' && request.url.path == '/projects') {
      return _json(projects, 200);
    }
    if (request.method == 'POST' && request.url.path == '/projects') {
      final body = jsonDecode(request.body) as Map;
      addProject(body['name'] as String);
      return _json(projects.last, 201);
    }
    if (request.method == 'POST' && request.url.path == '/notifications') {
      notifications.add(jsonDecode(request.body) as Map<String, Object?>);
      return _json({
        'sent': ['ntfy'],
      }, 200);
    }
    if (request.method == 'GET' && segments.length == 3) {
      return _json(blocksByProject[segments[1]], 200);
    }
    if (request.method == 'POST' && segments.length == 3) {
      return _createBlock(segments[1], jsonDecode(request.body) as Map);
    }
    if (request.method == 'DELETE' && segments.first == 'blocks') {
      _removeBlock(segments[1]);
      return http.Response('', 204);
    }
    if (request.method == 'PATCH') {
      final block = _findBlock(segments[1]);
      final body = jsonDecode(request.body) as Map;
      block['data'] = body['data'];
      return _json(block, 200);
    }
    return _json({'error': 'Not found.'}, 404);
  }

  http.Response _createBlock(String projectId, Map<Object?, Object?> body) {
    final type = body['type'] as String;
    final initialData = _initialDataByType[type];
    if (initialData == null) {
      return _json({'error': 'Unknown block type "$type".'}, 400);
    }
    final id = addBlock(projectId, type, Map.of(initialData));
    return _json(_findBlock(id), 201);
  }

  void _removeBlock(String id) {
    for (final blocks in blocksByProject.values) {
      blocks.remove(_findBlockIn(blocks, id));
    }
  }

  Map<String, Object?>? _findBlockIn(
    List<Map<String, Object?>> blocks,
    String id,
  ) {
    for (final block in blocks) {
      if (block['id'] == id) {
        return block;
      }
    }
    return null;
  }

  Map<String, Object?> _findBlock(String id) {
    for (final blocks in blocksByProject.values) {
      final block = _findBlockIn(blocks, id);
      if (block != null) {
        return block;
      }
    }
    throw StateError('Unknown block $id');
  }

  http.Response _json(Object? body, int statusCode) {
    return http.Response(
      jsonEncode(body),
      statusCode,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  }
}
