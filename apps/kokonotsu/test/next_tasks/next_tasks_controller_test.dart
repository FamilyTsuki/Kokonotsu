import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/next_tasks/next_tasks_controller.dart';
import 'package:kokonotsu_client/testing.dart';

import '../support/test_app.dart';

FakeServer serverWithTasks() {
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

List<String> titlesOf(NextTasksController controller) {
  final titles = <String>[];
  for (final openTask in controller.openTasks) {
    titles.add(openTask.task.title);
  }
  return titles;
}

void main() {
  test('loads the open tasks of every project, urgent ones first', () async {
    final controller = NextTasksController(
      data: buildAppData(serverWithTasks()),
    );
    addTearDown(controller.dispose);

    await controller.load();

    expect(titlesOf(controller), ['Entraîner le 4B', 'Bloc métriques']);
    expect(controller.openTasks.first.project.name, 'GLaDOS');
  });

  test('a task marked done leaves the list and reaches the server', () async {
    final server = serverWithTasks();
    final controller = NextTasksController(data: buildAppData(server));
    addTearDown(controller.dispose);
    await controller.load();

    await controller.setDone(controller.openTasks.first, done: true);

    expect(titlesOf(controller), ['Bloc métriques']);
    final gladosBlock = server.blocksByProject.values.last.single;
    final tasks = (gladosBlock['data']! as Map)['tasks']! as List;
    expect((tasks.single as Map)['done'], isTrue);
  });
}
