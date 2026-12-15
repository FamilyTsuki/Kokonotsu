import 'package:kokonotsu_cli/kokonotsu_cli.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('adding a task creates the tasks block when needed', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');

    final run = await runAgainst(server, [
      'task',
      'add',
      'Kokonotsu',
      'Écrire',
      'la',
      'CLI',
    ]);

    expect(run.exitCode, successExitCode);
    expect(run.output, 'Tâche 1 ajoutée à Kokonotsu : Écrire la CLI\n');
    expect(storedTasks(server, projectId), [
      {'id': '1', 'title': 'Écrire la CLI', 'done': false},
    ]);
  });

  test('marks a task as done then as not done', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addTasksBlock(projectId, [
      {'id': '1', 'title': 'Serveur', 'done': false},
    ]);

    final doneRun = await runAgainst(server, [
      'task',
      'done',
      'Kokonotsu',
      '1',
    ]);
    final doneTasks = List.of(storedTasks(server, projectId));
    final undoRun = await runAgainst(server, [
      'task',
      'undo',
      'Kokonotsu',
      '1',
    ]);

    expect(doneRun.output, 'Tâche 1 faite : Serveur\n');
    expect(doneTasks, [
      {'id': '1', 'title': 'Serveur', 'done': true},
    ]);
    expect(undoRun.output, 'Tâche 1 à faire : Serveur\n');
    expect(storedTasks(server, projectId), [
      {'id': '1', 'title': 'Serveur', 'done': false},
    ]);
  });

  test('fails on an unknown task', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addTasksBlock(projectId, []);

    final run = await runAgainst(server, ['task', 'done', 'Kokonotsu', '9']);

    expect(run.exitCode, failureExitCode);
    expect(run.errors, 'Aucune tâche 9 dans Kokonotsu.\n');
  });

  test('fails when the project has no tasks', () async {
    final server = FakeServer();
    server.addProject('Kokonotsu');

    final run = await runAgainst(server, ['task', 'done', 'Kokonotsu', '1']);

    expect(run.exitCode, failureExitCode);
    expect(run.errors, 'Le projet « Kokonotsu » n\'a pas de tâches.\n');
  });
}
