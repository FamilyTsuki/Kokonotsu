import 'package:kokonotsu_cli/kokonotsu_cli.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('writes a journal entry with a text', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');

    final run = await runAgainst(server, [
      'journal',
      'add',
      '--text',
      'Le widget lit la copie locale.',
      'Kokonotsu',
      'Synchro',
      'finie',
    ]);

    expect(run.exitCode, successExitCode);
    expect(run.output, 'Note 1 écrite dans Kokonotsu : Synchro finie\n');
    final storedEntry = storedJournalEntries(server, projectId).single as Map;
    expect(storedEntry['title'], 'Synchro finie');
    expect(storedEntry['text'], 'Le widget lit la copie locale.');
  });

  test('writes a journal entry without text', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');

    final run = await runAgainst(server, [
      'journal',
      'add',
      'Kokonotsu',
      'Début',
    ]);

    expect(run.exitCode, successExitCode);
    final storedEntry = storedJournalEntries(server, projectId).single as Map;
    expect(storedEntry['text'], '');
  });

  test('needs a title', () async {
    final server = FakeServer();
    server.addProject('Kokonotsu');

    final run = await runAgainst(server, ['journal', 'add', 'Kokonotsu']);

    expect(run.exitCode, usageExitCode);
  });
}
