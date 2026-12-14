import 'package:kokonotsu_cli/kokonotsu_cli.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:test/test.dart';

import 'support.dart';

FakeServer serverWithTask() {
  final server = FakeServer();
  final projectId = server.addProject('Kokonotsu');
  server.addTasksBlock(projectId, [
    {'id': '1', 'title': 'CLI', 'done': false, 'due': null},
  ]);
  return server;
}

void main() {
  test('renames a task with a title of several words', () async {
    final server = serverWithTask();

    final run = await runAgainst(server, [
      'task',
      'rename',
      'Kokonotsu',
      '1',
      'Commande',
      'koko',
    ]);

    expect(run.exitCode, successExitCode);
    expect(run.output, 'Tâche 1 renommée dans Kokonotsu : Commande koko\n');
  });

  test('removes a task', () async {
    final server = serverWithTask();

    final run = await runAgainst(server, ['task', 'remove', 'Kokonotsu', '1']);

    expect(run.exitCode, successExitCode);
    expect(run.output, 'Tâche 1 supprimée de Kokonotsu : CLI\n');
    final projectId = server.projects.single['id']! as String;
    expect(storedTasks(server, projectId), isEmpty);
  });
}
