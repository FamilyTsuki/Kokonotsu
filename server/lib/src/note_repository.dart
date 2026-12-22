import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'sync/changes.dart';

abstract interface class NoteRepository {
  Future<Note?> findNote(String id);
  Future<void> saveNote(Note note);
  Future<Changes<Note>> listNotesChangedSince(int number);
}
