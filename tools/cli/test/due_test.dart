import 'package:kokonotsu_cli/kokonotsu_cli.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('adds a task with a due date', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');

    final run = await runAgainst(server, [
      'task',
      'add',
      '--due',
      '2026-12-20',
      'Kokonotsu',
      'CLI',
    ]);

    expect(run.exitCode, successExitCode);
    expect(storedTasks(server, projectId), [
      {'id': '1', 'title': 'CLI', 'done': false, 'due': '2026-12-20'},
    ]);
  });

  test('sets then removes a due date', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addTasksBlock(projectId, [
      {'id': '1', 'title': 'CLI', 'done': false},
    ]);

    final setRun = await runAgainst(server, [
      'task',
      'due',
      'Kokonotsu',
      '1',
      '2026-12-20',
    ]);
    final clearRun = await runAgainst(server, [
      'task',
      'due',
      'Kokonotsu',
      '1',
      'aucune',
    ]);

    expect(setRun.output, 'Tâche 1 à rendre le 2026-12-20 : CLI\n');
    expect(clearRun.output, 'Tâche 1 sans échéance : CLI\n');
    expect(storedTasks(server, projectId), [
      {'id': '1', 'title': 'CLI', 'done': false},
    ]);
  });

  test('rejects a badly written date', () async {
    final server = FakeServer();
    server.addProject('Kokonotsu');

    final run = await runAgainst(server, [
      'task',
      'add',
      '--due',
      '20/12',
      'Kokonotsu',
      'CLI',
    ]);

    expect(run.exitCode, usageExitCode);
    expect(run.errors, contains('Date « 20/12 » invalide'));
  });

  test('shows the due date of a task', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addTasksBlock(projectId, [
      {'id': '1', 'title': 'CLI', 'done': false, 'due': '2026-12-20'},
    ]);

    final run = await runAgainst(server, ['show', 'Kokonotsu']);

    expect(run.output, contains('[ ] 1  CLI  (échéance 2026-12-20)'));
  });
}
