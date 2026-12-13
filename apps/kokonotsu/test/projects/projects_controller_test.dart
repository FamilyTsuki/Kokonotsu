import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/projects/progress_label.dart';
import 'package:kokonotsu/projects/projects_controller.dart';

import '../support/fake_server.dart';
import '../support/test_app.dart';

ProjectsController buildController(FakeServer server) {
  final session = buildSignedInSession(server);
  return ProjectsController(
    apiClient: session.apiClient,
    registry: buildRegistry(),
    session: session,
  );
}

void main() {
  test('loads projects with their progress', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addTasksBlock(projectId, [
      {'id': '1', 'title': 'Serveur', 'done': true},
      {'id': '2', 'title': 'App', 'done': false},
    ]);
    final controller = buildController(server);

    await controller.load();

    expect(controller.projects.single.project.name, 'Kokonotsu');
    expect(controller.projects.single.progress, 0.5);
    expect(controller.errorMessage, isNull);
  });

  test('a project without measured blocks has no progress', () async {
    final server = FakeServer();
    server.addProject('Kokonotsu');
    final controller = buildController(server);

    await controller.load();

    expect(controller.projects.single.progress, isNull);
  });

  test('creating a project reloads the list', () async {
    final server = FakeServer();
    final controller = buildController(server);

    await controller.createProject('Site perso');

    expect(controller.projects.single.project.name, 'Site perso');
  });

  test('formats progress as a percentage', () {
    expect(formatProgress(0.425), '43 %');
    expect(formatProgress(null), '—');
  });
}
