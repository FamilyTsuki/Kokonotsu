part of 'api_client.dart';

const _notesPath = '/notes';
const _projectField = 'project_id';

extension NoteClient on ApiClient {
  Future<Note> addNote(
    String text, {
    String? projectId,
    NoteKind kind = NoteKind.note,
  }) async {
    final body = await _send(
      'POST',
      _notesPath,
      body: {'text': text, 'kind': kind.name, _projectField: projectId},
    );
    return Note.fromJson(body as Map<String, Object?>);
  }

  Future<List<Note>> listNotes({String? projectId, String? status}) async {
    final query = <String, String>{
      _projectField: ?projectId,
      'status': ?status,
    };
    final uri = Uri(path: _notesPath, queryParameters: query);
    final body = await _send('GET', uri.toString());
    return [
      for (final item in body as List)
        Note.fromJson(item as Map<String, Object?>),
    ];
  }

  Future<Note> fileNote(String id, String projectId) async {
    final body = await _send(
      'PATCH',
      '$_notesPath/${Uri.encodeComponent(id)}',
      body: {_projectField: projectId},
    );
    return Note.fromJson(body as Map<String, Object?>);
  }
}
