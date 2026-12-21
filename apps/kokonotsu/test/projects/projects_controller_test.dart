import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/blocks/journal/journal_entry_draft.dart';
import 'package:kokonotsu/projects/projects_controller.dart';
import 'package:kokonotsu/widget/widget_publisher.dart';
import 'package:kokonotsu_client/testing.dart';

import '../support/recording_publisher.dart';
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

  test('adds a task to a project without opening it', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addTasksBlock(projectId, [
      {'id': '1', 'title': 'Serveur', 'done': true},
    ]);
    final controller = buildController(server);
    await controller.load();

    await controller.addTask(projectId, 'App');

    final tasks = server.blocksByProject[projectId]!.single['data']! as Map;
    expect(tasks['tasks'], hasLength(2));
    expect(controller.projects.single.progress, 0.5);
  });

  test('a quick task creates the tasks block when missing', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    final controller = buildController(server);
    await controller.load();

    await controller.addTask(projectId, 'Première tâche');

    expect(server.blocksByProject[projectId]!.single['type'], 'tasks');
    expect(controller.projects.single.progress, 0);
  });

  test('writes a note in the project journal', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    final controller = buildController(server);
    await controller.load();

    await controller.writeJournalEntry(
      projectId,
      const JournalEntryDraft(title: 'Idée', text: 'Mode hors ligne'),
    );

    final journal = server.blocksByProject[projectId]!.single;
    expect(journal['type'], 'journal');
    final entries = (journal['data']! as Map)['entries']! as List;
    expect((entries.single as Map)['title'], 'Idée');
  });

  test('renaming a project sends the new name', () async {
    final server = FakeServer();
    server.addProject('Kokonotsu');
    final controller = buildController(server);
    await controller.load();

    await controller.renameProject(
      controller.projects.single.project,
      'Suivi des projets',
    );

    expect(controller.projects.single.project.name, 'Suivi des projets');
    expect(server.projects.single['name'], 'Suivi des projets');
  });

  test('deleting a project removes it from the list and the server', () async {
    final server = FakeServer();
    server.addProject('Kokonotsu');
    server.addProject('GLaDOS');
    final controller = buildController(server);
    await controller.load();

    await controller.deleteProject(controller.projects.last.project);

    expect(controller.projects.single.project.name, 'Kokonotsu');
    expect(server.projects.last['deleted_at'], isNotNull);
  });
}
