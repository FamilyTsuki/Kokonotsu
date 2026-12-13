import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/projects/projects_controller.dart';
import 'package:kokonotsu/widget/widget_project.dart';
import 'package:kokonotsu/widget/widget_publisher.dart';
import 'package:kokonotsu_client/testing.dart';

import '../support/test_app.dart';

ProjectsController buildController(
  FakeServer server, {
  WidgetPublisher publisher = const NoWidgetPublisher(),
}) {
  return ProjectsController(
    data: buildAppData(server),
    widgetPublisher: publisher,
  );
}

class RecordingPublisher implements WidgetPublisher {
  List<WidgetProject> published = [];

  @override
  Future<void> publish(List<WidgetProject> projects) async {
    published = projects;
  }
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
    expect(controller.syncProblem, isNull);
  });

  test('a project without measured blocks has no progress', () async {
    final server = FakeServer();
    server.addProject('Kokonotsu');
    final controller = buildController(server);

    await controller.load();

    expect(controller.projects.single.progress, isNull);
  });

  test('creating a project reloads the list and sends it', () async {
    final server = FakeServer();
    final controller = buildController(server);

    await controller.createProject('Site perso');

    expect(controller.projects.single.project.name, 'Site perso');
    expect(server.projects.single['name'], 'Site perso');
  });

  test('creating a project offline keeps it on the device', () async {
    final server = FakeServer();
    server.offline = true;
    final controller = buildController(server);

    await controller.createProject('Site perso');

    expect(controller.projects.single.project.name, 'Site perso');
    expect(controller.syncProblem, contains('Hors ligne'));
    expect(server.projects, isEmpty);
  });

  test('loading projects sends them to the widget', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addTasksBlock(projectId, [
      {'id': '1', 'title': 'Serveur', 'done': true},
    ]);
    final publisher = RecordingPublisher();
    final controller = buildController(server, publisher: publisher);

    await controller.load();

    expect(publisher.published.single.name, 'Kokonotsu');
    expect(publisher.published.single.tasksDone, 1);
  });
}
