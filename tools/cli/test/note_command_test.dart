import 'package:kokonotsu_cli/kokonotsu_cli.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('koko note crée une idée, la liste et la range', () async {
    final server = FakeServer();
    final project = server.addProject('Jardin');
    final created = await runAgainst(server, [
      'note',
      '--kind',
      'idea',
      'Planter',
      'du basilic',
    ]);
    expect(created.exitCode, successExitCode);
    final note = server.notes.values.single;
    expect(note.kind.value, NoteKind.idea);
    expect(note.status.value, NoteStatus.inbox);
    final list = await runAgainst(server, [
      'note',
      '--list',
      '--status',
      'inbox',
    ]);
    expect(list.output, contains('Planter du basilic'));
    final filed = await runAgainst(server, [
      'note',
      '--file',
      note.id,
      '-p',
      'jardin',
    ]);
    expect(filed.exitCode, successExitCode);
    expect(server.notes[note.id]!.projectId.value, project);
    expect(
      (await runAgainst(server, [
        'note',
        '--list',
        '--status',
        'inbox',
      ])).output,
      isEmpty,
    );
  });

  test('un projet inconnu ne crée pas de note', () async {
    final server = FakeServer();
    final result = await runAgainst(server, ['note', '-p', 'Inconnu', 'Essai']);
    expect(result.exitCode, failureExitCode);
    expect(server.notes, isEmpty);
  });
}
