import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'local_database.dart';

class DriftNotes {
  DriftNotes(this.database);

  final LocalDatabase database;

  Future<LocalNote?> row(String id) {
    final query = database.select(database.localNotes);
    query.where((table) => table.id.equals(id));
    return query.getSingleOrNull();
  }

  Future<Note?> find(String id) async {
    final stored = await row(id);
    if (stored == null) {
      return null;
    }
    return _read(stored);
  }

  Future<List<Note>> list({bool pendingOnly = false}) async {
    final query = database.select(database.localNotes);
    if (pendingOnly) {
      query.where((table) => table.pending.equals(true));
    }
    final notes = <Note>[];
    for (final row in await query.get()) {
      final note = _read(row);
      if (pendingOnly || !note.isDeleted) {
        notes.add(note);
      }
    }
    return notes;
  }

  Future<void> save(Note note, {required bool pending}) async {
    await database
        .into(database.localNotes)
        .insertOnConflictUpdate(
          LocalNotesCompanion.insert(
            id: note.id,
            projectId: Value(note.projectId.value),
            content: jsonEncode(note.toJson()),
            pending: pending,
          ),
        );
  }

  Future<void> detachFromProject(String projectId, DateTime deletedAt) async {
    final query = database.select(database.localNotes);
    query.where((table) => table.projectId.equals(projectId));
    for (final row in await query.get()) {
      await save(_read(row).detachFromProject(deletedAt), pending: row.pending);
    }
  }

  Future<void> markSent(List<Note> sent) async {
    for (final note in sent) {
      final update = database.update(database.localNotes);
      update.where(
        (table) =>
            table.id.equals(note.id) &
            table.content.equals(jsonEncode(note.toJson())),
      );
      await update.write(const LocalNotesCompanion(pending: Value(false)));
    }
  }

  Note _read(LocalNote row) {
    return Note.fromJson(jsonDecode(row.content) as Map<String, Object?>);
  }
}
