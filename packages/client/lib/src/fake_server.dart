import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';

const _initialDataByType = <String, Map<String, Object?>>{
  'tasks': {'tasks': <Object?>[]},
  'milestones': {'milestones': <Object?>[]},
  'journal': {'entries': <Object?>[]},
  'links': {'links': <Object?>[]},
};

/// Faux serveur en mémoire qui répond comme l'API Kokonotsu.
class FakeServer {
  final notes = <String, Note>{};
  final List<Map<String, Object?>> projects = [];
  final Map<String, List<Map<String, Object?>>> blocksByProject = {};
  final List<Map<String, Object?>> notifications = [];

  /// Corps des requêtes `/sync` reçues, dans l'ordre.
  final List<Map<String, Object?>> syncRequests = [];

  /// Quand `true`, le serveur semble injoignable.
  bool offline = false;

  /// Quand `true`, le serveur refuse le token de toutes les requêtes.
  bool rejectedToken = false;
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

  String addJournalBlock(String projectId, List<Map<String, Object?>> entries) {
    return addBlock(projectId, 'journal', {'entries': entries});
  }

  String addLinksBlock(String projectId, List<Map<String, Object?>> links) {
    return addBlock(projectId, 'links', {'links': links});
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
    if (offline) {
      throw http.ClientException('Connection refused', request.url);
    }
    if (rejectedToken) {
      return _json({'error': 'Invalid token.'}, 401);
    }
    final segments = request.url.pathSegments;
    if (segments.first == 'notes') {
      return _noteRequest(request);
    }
    if (request.method == 'POST' && request.url.path == '/auth/logout') {
      return http.Response('', 204);
    }
    if (request.method == 'POST' && request.url.path == '/sync') {
      return _sync(jsonDecode(request.body) as Map<String, Object?>);
    }
    if (request.method == 'GET' && request.url.path == '/projects') {
      return _json(_activeProjects(), 200);
    }
    if (request.method == 'POST' && request.url.path == '/projects') {
      final body = jsonDecode(request.body) as Map;
      addProject(body['name'] as String);
      final description = body['description'];
      if (description is String) {
        projects.last['description'] = description;
      }
      return _json(projects.last, 201);
    }
    if (request.method == 'GET' && request.url.path == '/notifications') {
      return _json(_notificationFeed(request.url), 200);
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
    if (segments.first == 'projects' && segments.length == 2) {
      return _changeProject(request.method, segments[1], request.body);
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

  http.Response _noteRequest(http.Request request) {
    if (request.method == 'GET') {
      final query = request.url.queryParameters;
      final results = <Map<String, Object?>>[];
      for (final note in notes.values) {
        if (query.containsKey('project_id') &&
            query['project_id'] != note.projectId.value) {
          continue;
        }
        if (query.containsKey('status') &&
            query['status'] != note.status.value.name) {
          continue;
        }
        results.add(note.toJson());
      }
      return _json(results, 200);
    }
    final body = jsonDecode(request.body) as Map;
    final id = body['project_id'] as String?;
    if (request.method == 'POST') {
      final note = Note.create(
        text: body['text'] as String,
        projectId: id,
        kind: NoteKind.values.byName(body['kind'] as String),
      );
      notes[note.id] = note;
      return _json(note.toJson(), 201);
    }
    final existing = notes[request.url.pathSegments.last];
    if (existing == null) {
      return _json({'error': 'Note not found.'}, 404);
    }
    final filed = existing.file(id, DateTime.now());
    notes[filed.id] = filed;
    return _json(filed.toJson(), 200);
  }

  List<Map<String, Object?>> _activeProjects() {
    final active = <Map<String, Object?>>[];
    for (final project in projects) {
      if (project['deleted_at'] == null) {
        active.add(project);
      }
    }
    return active;
  }

  /// Renomme ou décrit (`PATCH`), ou supprime (`DELETE`) un projet.
  http.Response _changeProject(String method, String id, String body) {
    Map<String, Object?>? project;
    for (final candidate in _activeProjects()) {
      if (candidate['id'] == id) {
        project = candidate;
      }
    }
    if (project == null) {
      return _json({'error': 'Project "$id" does not exist.'}, 404);
    }
    if (method == 'DELETE') {
      project['deleted_at'] = '2026-12-14T10:00:00.000Z';
      return http.Response('', 204);
    }
    final changes = jsonDecode(body) as Map;
    for (final field in const ['name', 'description']) {
      if (changes.containsKey(field)) {
        project[field] = changes[field];
      }
    }
    return _json(project, 200);
  }

  /// Les notifications reçues, numérotées à partir de 1 dans l'ordre d'envoi.
  Map<String, Object?> _notificationFeed(Uri url) {
    final afterNumber = int.parse(url.queryParameters['after'] ?? '0');
    final newer = <Map<String, Object?>>[];
    for (var index = afterNumber; index < notifications.length; index++) {
      final sent = notifications[index];
      newer.add({
        'number': index + 1,
        'title': sent['title'] ?? 'Kokonotsu',
        'message': sent['message'],
        'sent_at': '2026-12-14T09:00:00.000Z',
      });
    }
    return {'notifications': newer, 'last_number': notifications.length};
  }

  /// Garde la version reçue de chaque élément, sans fusion, et renvoie tout.
  http.Response _sync(Map<String, Object?> body) {
    syncRequests.add(body);
    for (final project in body['projects'] as List) {
      _storeProject(project as Map<String, Object?>);
    }
    for (final block in body['blocks'] as List) {
      _storeBlock(block as Map<String, Object?>);
    }
    for (final item in body['notes'] as List? ?? const []) {
      final note = Note.fromJson(item as Map<String, Object?>);
      notes[note.id] = note;
    }
    final allBlocks = <Map<String, Object?>>[];
    for (final blocks in blocksByProject.values) {
      allBlocks.addAll(blocks);
    }
    return _json({
      'change_number': syncRequests.length,
      'projects': projects,
      'blocks': allBlocks,
      'notes': [for (final note in notes.values) note.toJson()],
    }, 200);
  }

  void _storeProject(Map<String, Object?> project) {
    final id = project['id'] as String;
    for (var index = 0; index < projects.length; index++) {
      if (projects[index]['id'] == id) {
        projects[index] = project;
        return;
      }
    }
    projects.add(project);
    blocksByProject[id] = [];
  }

  void _storeBlock(Map<String, Object?> block) {
    final projectId = block['project_id'] as String;
    if (!blocksByProject.containsKey(projectId)) {
      blocksByProject[projectId] = [];
    }
    final projectBlocks = blocksByProject[projectId]!;
    projectBlocks.remove(_findBlockIn(projectBlocks, block['id'] as String));
    projectBlocks.add(block);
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
