import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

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
    final id = _newId();
    blocksByProject[projectId]!.add({
      'id': id,
      'project_id': projectId,
      'type': 'tasks',
      'position': blocksByProject[projectId]!.length,
      'schema_version': 1,
      'data': {'tasks': tasks},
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
      final id = addTasksBlock(segments[1], []);
      return _json(_findBlock(id), 201);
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
