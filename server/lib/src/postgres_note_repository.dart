import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:postgres/postgres.dart';

import 'note_repository.dart';
import 'sync/changes.dart';

const _upsert = '''
  INSERT INTO notes (id, content) VALUES (@id, @content)
  ON CONFLICT (id) DO UPDATE SET content = EXCLUDED.content,
    change_number = nextval('change_numbers')
''';
const _changed = '''
  SELECT content, change_number FROM notes
  WHERE change_number > @since ORDER BY change_number
''';
const _byProject =
    "SELECT content FROM notes WHERE content->>'project_id' = @id";
const _byId = 'SELECT content FROM notes WHERE id = @id';

class PostgresNoteRepository implements NoteRepository {
  PostgresNoteRepository(this._session);

  final Session _session;

  @override
  Future<Note?> findNote(String id) async {
    final rows = await _session.execute(
      Sql.named(_byId),
      parameters: {'id': id},
    );
    if (rows.isEmpty) {
      return null;
    }
    return _read(rows.single);
  }

  @override
  Future<void> saveNote(Note note) async {
    await _session.execute(
      Sql.named(_upsert),
      parameters: {
        'id': note.id,
        'content': TypedValue(Type.jsonb, note.toJson()),
      },
    );
  }

  @override
  Future<Changes<Note>> listNotesChangedSince(int number) async {
    final rows = await _session.execute(
      Sql.named(_changed),
      parameters: {'since': number},
    );
    final notes = <Note>[];
    for (final row in rows) {
      notes.add(_read(row));
      number = row.last as int;
    }
    return Changes(notes, number);
  }

  Future<void> detachFromProject(String projectId, DateTime deletedAt) async {
    final rows = await _session.execute(
      Sql.named(_byProject),
      parameters: {'id': projectId},
    );
    for (final row in rows) {
      await saveNote(_read(row).detachFromProject(deletedAt));
    }
  }

  Note _read(ResultRow row) => Note.fromJson(row.first as Map<String, Object?>);
}
