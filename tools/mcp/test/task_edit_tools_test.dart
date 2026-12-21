import 'package:kokonotsu_client/testing.dart';
import 'package:test/test.dart';

import 'support.dart';

Future<FakeServer> serverWithTask() async {
  final fakeServer = FakeServer();
  final projectId = fakeServer.addProject('Kokonotsu');
  fakeServer.addTasksBlock(projectId, [
    {'id': '1', 'title': 'CLI', 'done': false, 'due': null},
  ]);
  return fakeServer;
}

void main() {
  test('renames a task', () async {
    final connection = await connectTo(await serverWithTask());

    final result = await callTool(connection, 'rename_task', {
      'project': 'Kokonotsu',
      'task_id': '1',
      'title': 'Commande koko',
    });

    final task = (resultJson(result) as Map)['task'] as Map;
    expect(task['title'], 'Commande koko');
  });

  test('removes a task', () async {
    final fakeServer = await serverWithTask();
    final connection = await connectTo(fakeServer);

    final result = await callTool(connection, 'remove_task', {
      'project': 'Kokonotsu',
      'task_id': '1',
    });

    final task = (resultJson(result) as Map)['task'] as Map;
    expect(task['title'], 'CLI');
    final block = fakeServer.blocksByProject.values.single.single;
    expect((block['data']! as Map)['tasks'], isEmpty);
  });
}
