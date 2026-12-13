import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/projects/project_controller.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';

import '../support/test_app.dart';

Future<ProjectController> buildController(
  FakeServer server,
  String projectId,
) async {
  final data = buildAppData(server);
  await data.syncer.sync();
  return ProjectController(
    data: data,
    project: (await data.store.findProject(projectId))!,
  );
}

void main() {
  test('loads the blocks of the project', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addTasksBlock(projectId, []);
    final controller = await buildController(server, projectId);

    await controller.load();

    expect(controller.blocks.single.type, 'tasks');
  });

  test('adding a block reloads the blocks', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    final controller = await buildController(server, projectId);

    await controller.addBlock('tasks');

    expect(controller.blocks, hasLength(1));
  });

  test('updating a block replaces it in the list', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addTasksBlock(projectId, []);
    final controller = await buildController(server, projectId);
    await controller.load();
    final Block block = controller.blocks.single;

    await controller.updateBlockData(block, {
      'tasks': [
        {'id': '1', 'title': 'Serveur', 'done': true},
      ],
    });

    expect(controller.blocks.single.data['tasks'], hasLength(1));
  });

  test('removing a block reloads the blocks', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addTasksBlock(projectId, []);
    final controller = await buildController(server, projectId);
    await controller.load();

    await controller.removeBlock(controller.blocks.single);

    expect(controller.blocks, isEmpty);
    final serverBlock = server.blocksByProject[projectId]!.single;
    expect(serverBlock['deleted_at'], isNotNull);
  });
}
