import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:test/test.dart';

import 'support.dart';

FakeServer serverWithTwoProjects() {
  final server = FakeServer();
  final kokonotsuId = server.addProject('Kokonotsu');
  server.addTasksBlock(kokonotsuId, [
    {'id': '1', 'title': 'Bloc métriques', 'done': false, 'due': null},
    {'id': '2', 'title': 'Serveur', 'done': true, 'due': null},
  ]);
  final gladosId = server.addProject('GLaDOS');
  server.addTasksBlock(gladosId, [
    {'id': '1', 'title': 'Entraîner le 4B', 'done': false, 'due': '2026-12-20'},
  ]);
  return server;
}

void main() {
  test(
    'gives the open tasks of every project, the urgent ones first',
    () async {
      final server = serverWithTwoProjects();

      final openTasks = await buildActions(server).nextTasks();

      expect(openTasks, hasLength(2));
      expect(openTasks.first.task.title, 'Entraîner le 4B');
      expect(openTasks.first.project.name, 'GLaDOS');
      expect(openTasks.last.task.title, 'Bloc métriques');
    },
  );

  test('keeps only the first tasks with a limit', () async {
    final server = serverWithTwoProjects();

    final openTasks = await buildActions(server).nextTasks(limit: 1);

    expect(openTasks.single.task.title, 'Entraîner le 4B');
  });
}
