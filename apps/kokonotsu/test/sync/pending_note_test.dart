import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/sync/server_changes.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_sync/kokonotsu_sync.dart';

import '../support/test_store.dart';

void main() {
  test('une édition pendant un envoi reste en attente', () async {
    final store = openTestStore();
    final note = Note.create(text: 'Avant');
    await store.saveNote(note, pending: true);
    final sent = await store.listPendingChanges();
    final date = note.createdAt.add(const Duration(seconds: 1));
    await store.saveNote(
      note.copyWith(text: NoteField('Après', date)),
      pending: true,
    );
    await store.markSent(sent);
    await applyServerChanges(
      store,
      SyncResponse(
        changeNumber: 1,
        projects: [],
        blocks: [],
        notes: [note.copyWith(kind: NoteField(NoteKind.idea, date))],
      ),
    );
    final pending = (await store.listPendingChanges()).notes.single;
    expect(pending.text.value, 'Après');
    expect(pending.kind.value, NoteKind.idea);
  });
}
