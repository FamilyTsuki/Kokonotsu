import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('lists projects with their progress', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addTasksBlock(projectId, [
      {'id': '1', 'title': 'Serveur', 'done': true},
      {'id': '2', 'title': 'CLI', 'done': false},
    ]);

    final summaries = await buildActions(server).listProjects();

    expect(summaries.single.project.name, 'Kokonotsu');
    expect(summaries.single.progress, 0.5);
  });

  test('finds a project by its name, ignoring case', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');

    final details = await buildActions(server).getProject('KOKONOTSU');

    expect(details.project.id, projectId);
    expect(readTasks(details.blocks), isEmpty);
  });

  test('gives the tasks and milestones of a project', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addTasksBlock(projectId, [
      {'id': '1', 'title': 'CLI', 'done': true},
    ]);
    server.addMilestonesBlock(projectId, [
      {'id': '1', 'title': 'Version 1', 'reached': false},
    ]);

    final details = await buildActions(server).getProject('Kokonotsu');

    expect(readTasks(details.blocks).single.title, 'CLI');
    expect(readMilestones(details.blocks).single.title, 'Version 1');
    expect(details.progress, 0.5);
  });

  test('gives the journal of a project, newest entries first', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addJournalBlock(projectId, [
      {
        'id': '1',
        'title': 'Début',
        'text': '',
        'written_at': '2026-12-14T09:00:00.000Z',
      },
      {
        'id': '2',
        'title': 'Serveur prêt',
        'text': 'La route de synchro marche.',
        'written_at': '2026-12-15T09:00:00.000Z',
      },
    ]);

    final details = await buildActions(server).getProject('Kokonotsu');

    final journal = readJournal(details.blocks);
    expect(journal.first.title, 'Serveur prêt');
    expect(journal.last.title, 'Début');
    expect(details.progress, isNull);
  });

  test('finds a project by its id', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');

    final details = await buildActions(server).getProject(projectId);

    expect(details.project.name, 'Kokonotsu');
  });

  test('fails on an unknown project', () async {
    final actions = buildActions(FakeServer());

    await expectLater(
      actions.getProject('Inconnu'),
      throwsA(isA<ActionException>()),
    );
  });

  test('fails when two projects have the same name', () async {
    final server = FakeServer();
    server.addProject('Kokonotsu');
    server.addProject('kokonotsu');

    await expectLater(
      buildActions(server).getProject('Kokonotsu'),
      throwsA(isA<ActionException>()),
    );
  });

  test('creates a project', () async {
    final server = FakeServer();

    final project = await buildActions(server).createProject('Essai');

    expect(project.name, 'Essai');
    expect(server.projects.single['name'], 'Essai');
  });
}
