import 'dart:io';

import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:postgres/postgres.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'json_http.dart';
import 'note_fields.dart';
import 'postgres_note_repository.dart';
import 'postgres_project_repository.dart';
import 'progress/request_errors.dart';
import 'progress/request_fields.dart';

class NoteRoutes {
  NoteRoutes(this.pool);

  final Pool<void> pool;

  void register(Router router) {
    router.get('/notes', _list);
    router.post('/notes', _create);
    router.get('/notes/<id>', _read);
    router.patch('/notes/<id>', _patch);
    router.delete('/notes/<id>', _delete);
  }

  Future<Response> _list(Request request) async {
    final notes = await PostgresNoteRepository(pool).listNotesChangedSince(0);
    final project = request.url.queryParameters[projectField];
    final status = request.url.queryParameters[statusField];
    final result = <Map<String, Object?>>[];
    for (final note in notes.items.reversed) {
      if (note.isDeleted ||
          (project != null && note.projectId.value != project)) {
        continue;
      }
      if (status == null || note.status.value.name == status) {
        result.add(note.toJson());
      }
    }
    return jsonResponse(HttpStatus.ok, result);
  }

  Future<Note> _find(Session session, String id) async {
    if (isNoteId(id)) {
      final note = await PostgresNoteRepository(session).findNote(id);
      if (note != null && !note.isDeleted) {
        return note;
      }
    }
    throw const ResourceNotFoundException('Note not found.');
  }

  Future<Response> _read(Request request, String id) {
    return respondWithErrors(() async {
      final note = await _find(pool, id);
      return jsonResponse(HttpStatus.ok, note.toJson());
    });
  }

  Future<Response> _create(Request request) {
    return respondWithErrors(() async {
      final body = await readRequestObject(request);
      final note = Note.create(text: readRequiredText(body, textField));
      return _write((tx) async {
        final created = editNote(note, body, note.createdAt);
        await _save(tx, created);
        return createdResponse('/notes/${created.id}', created.toJson());
      });
    });
  }

  Future<Response> _patch(Request request, String id) {
    return respondWithErrors(() async {
      final body = await readRequestObject(request);
      return _write((tx) async {
        final note = await _find(tx, id);
        final updated = editNote(note, body, DateTime.now().toUtc());
        await _save(tx, updated);
        return jsonResponse(HttpStatus.ok, updated.toJson());
      });
    });
  }

  Future<Response> _delete(Request request, String id) {
    return respondWithErrors(
      () => _write((tx) async {
        final note = await _find(tx, id);
        await _save(tx, note.copyWith(deletedAt: DateTime.now().toUtc()));
        return Response(HttpStatus.noContent);
      }),
    );
  }

  Future<Response> _write(Future<Response> Function(TxSession) action) {
    return pool.runTx((tx) async {
      await tx.execute(
        'LOCK TABLE projects, notes IN SHARE ROW EXCLUSIVE MODE',
      );
      return action(tx);
    });
  }

  Future<void> _save(Session session, Note note) async {
    final id = note.projectId.value;
    if (id != null) {
      final project = await PostgresProjectRepository(session).findProject(id);
      if (project == null || project.isDeleted) {
        throw const ResourceNotFoundException('Project not found.');
      }
    }
    await PostgresNoteRepository(session).saveNote(note);
  }
}
