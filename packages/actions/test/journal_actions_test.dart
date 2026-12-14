import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:test/test.dart';

import 'support.dart';

const toleratedClockGap = Duration(minutes: 1);

void main() {
  test('writing an entry creates the journal block when needed', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');

    final change = await buildActions(server).addJournalEntry(
      'Kokonotsu',
      'Synchro finie',
      text: 'Le widget lit la copie locale.',
    );

    expect(change.project.id, projectId);
    expect(change.entry.id, '1');
    final storedEntry = storedJournalEntries(server, projectId).single as Map;
    expect(storedEntry['title'], 'Synchro finie');
    expect(storedEntry['text'], 'Le widget lit la copie locale.');
  });

  test('a new entry is dated now', () async {
    final server = FakeServer();
    server.addProject('Kokonotsu');

    final change = await buildActions(server)
        .addJournalEntry('Kokonotsu', 'Début');

    final gap = DateTime.now().difference(change.entry.writtenAt);
    expect(gap.abs(), lessThan(toleratedClockGap));
    expect(change.entry.text, '');
  });

  test('writes in the existing journal', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addJournalBlock(projectId, [
      {
        'id': '1',
        'title': 'Début',
        'text': '',
        'written_at': '2026-12-14T09:00:00.000Z',
      },
    ]);

    final change = await buildActions(server)
        .addJournalEntry('Kokonotsu', 'Suite');

    expect(change.entry.id, '2');
    expect(server.blocksByProject[projectId], hasLength(1));
    expect(storedJournalEntries(server, projectId), hasLength(2));
  });
}
