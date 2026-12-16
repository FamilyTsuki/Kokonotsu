import 'package:kokonotsu_cli/kokonotsu_cli.dart';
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
