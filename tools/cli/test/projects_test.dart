import 'package:kokonotsu_cli/kokonotsu_cli.dart';
import 'package:kokonotsu_cli/src/blocks/journal/journal_output.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('lists projects with their progress', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addTasksBlock(projectId, [
      {'id': '1', 'title': 'Serveur', 'done': true},
      {'id': '2', 'title': 'CLI', 'done': false},
    ]);

    final run = await runAgainst(server, ['projects']);

    expect(run.exitCode, successExitCode);
    expect(run.output, ' 50 %  Kokonotsu  ($projectId)\n');
  });

  test('says when there is no project', () async {
    final run = await runAgainst(FakeServer(), ['projects']);

    expect(run.output, 'Aucun projet.\n');
  });

  test('creates a project', () async {
    final server = FakeServer();

    final run = await runAgainst(server, ['create', 'Mon', 'projet']);

    expect(run.exitCode, successExitCode);
    expect(server.projects.single['name'], 'Mon projet');
  });

  test('shows the tasks of a project found by its name', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addTasksBlock(projectId, [
      {'id': '1', 'title': 'Serveur', 'done': true},
      {'id': '2', 'title': 'CLI', 'done': false},
    ]);

    final run = await runAgainst(server, ['show', 'kokonotsu']);

    expect(run.output, 'Kokonotsu : 50 %\n[x] 1  Serveur\n[ ] 2  CLI\n');
  });

  test('shows the milestones after the tasks', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addMilestonesBlock(projectId, [
      {'id': '1', 'title': 'Prototype', 'reached': true},
      {
        'id': '2',
        'title': 'Version 1',
        'reached': false,
        'target': '2027-01-31',
      },
    ]);

    final run = await runAgainst(server, ['show', 'Kokonotsu']);

    expect(
      run.output,
      'Kokonotsu : 50 %\n'
      'Aucune tâche.\n'
      'Étapes :\n'
      '[x] 1  Prototype\n'
      '[ ] 2  Version 1  (prévue le 2027-01-31)\n',
    );
  });

  test('shows the journal last, newest entries first', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addJournalBlock(projectId, [
      {
        'id': '1',
        'title': 'Début',
        'text': '',
        'written_at': '2026-12-14T09:00:00.000Z',
      },
      {
        'id': '2',
        'title': 'Serveur prêt',
        'text': 'La route de synchro marche.',
        'written_at': '2026-12-15T09:00:00.000Z',
      },
    ]);

    final run = await runAgainst(server, ['show', 'Kokonotsu']);

    final monday = formatMoment(DateTime.utc(2026, 12, 14, 9));
    final tuesday = formatMoment(DateTime.utc(2026, 12, 15, 9));
    expect(
      run.output,
      'Kokonotsu : —\n'
      'Aucune tâche.\n'
      'Journal :\n'
      '$tuesday  Serveur prêt\n'
      '    La route de synchro marche.\n'
      '$monday  Début\n',
    );
  });

  test('shows a moment in the local time', () {
    final moment = DateTime(2026, 12, 20, 9, 5);

    expect(formatMoment(moment.toUtc()), '2026-12-20 09:05');
  });

  test('fails on an unknown project', () async {
    final run = await runAgainst(FakeServer(), ['show', 'Inconnu']);

    expect(run.exitCode, failureExitCode);
    expect(run.errors, 'Aucun projet « Inconnu ».\n');
  });

  test('fails with a usage error when an argument is missing', () async {
    final run = await runAgainst(FakeServer(), ['show']);

    expect(run.exitCode, usageExitCode);
    expect(run.errors, contains('Argument <projet> manquant.'));
  });
}
