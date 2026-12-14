import 'package:kokonotsu_client/testing.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('gives the next tasks of every project', () async {
    final fakeServer = FakeServer();
    final kokonotsuId = fakeServer.addProject('Kokonotsu');
    fakeServer.addTasksBlock(kokonotsuId, [
      {'id': '1', 'title': 'Bloc métriques', 'done': false, 'due': null},
    ]);
    final gladosId = fakeServer.addProject('GLaDOS');
    fakeServer.addTasksBlock(gladosId, [
      {'id': '3', 'title': 'Entraîner', 'done': false, 'due': '2026-12-20'},
    ]);
    final connection = await connectTo(fakeServer);

    final result = await callTool(connection, 'get_next_tasks', {'limit': 1});

    expect(resultJson(result), [
      {
        'project': 'GLaDOS',
        'project_id': gladosId,
        'task': {
          'id': '3',
          'title': 'Entraîner',
          'done': false,
          'due': '2026-12-20',
        },
      },
    ]);
  });

  test('refuses a limit that is not a positive number', () async {
    final fakeServer = FakeServer();
    final connection = await connectTo(fakeServer);

    final result = await callTool(connection, 'get_next_tasks', {'limit': 0});

    expect(result.isError, isTrue);
  });
}
