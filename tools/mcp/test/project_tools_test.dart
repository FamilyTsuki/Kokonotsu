import 'package:kokonotsu_client/testing.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('offers all the tools', () async {
    final connection = await connectTo(FakeServer());

    final result = await connection.listTools();

    final names = <String>[];
    for (final tool in result.tools) {
      names.add(tool.name);
    }
    expect(
      names,
      unorderedEquals([
        'list_projects',
        'get_project',
        'create_project',
        'create_project_plan',
        'rename_project',
        'set_project_description',
        'delete_project',
        'get_next_tasks',
        'add_task',
        'complete_task',
        'reopen_task',
        'set_task_due',
        'rename_task',
        'remove_task',
        'add_milestone',
        'reach_milestone',
        'reopen_milestone',
        'set_milestone_target',
        'write_journal_entry',
        'add_link',
        'remove_link',
        'add_note',
        'list_notes',
        'file_note',
        'notify',
      ]),
    );
  });

  test('lists projects with their progress', () async {
    final fakeServer = FakeServer();
    final projectId = fakeServer.addProject('Kokonotsu');
    fakeServer.addTasksBlock(projectId, [
      {'id': '1', 'title': 'Serveur', 'done': true, 'due': null},
      {'id': '2', 'title': 'MCP', 'done': false, 'due': null},
    ]);
    final connection = await connectTo(fakeServer);

    final result = await callTool(connection, 'list_projects');

    expect(resultJson(result), [
      {
        'id': projectId,
        'name': 'Kokonotsu',
        'description': '',
        'progress_percent': 50,
      },
    ]);
  });

  test('gives the tasks of a project', () async {
    final fakeServer = FakeServer();
    final projectId = fakeServer.addProject('Kokonotsu');
    fakeServer.addTasksBlock(projectId, [
      {'id': '1', 'title': 'Serveur', 'done': true, 'due': null},
    ]);
    final connection = await connectTo(fakeServer);

    final result = await callTool(connection, 'get_project', {
      'project': 'kokonotsu',
    });

    expect(resultJson(result), {
      'id': projectId,
      'name': 'Kokonotsu',
      'description': '',
      'progress_percent': 100,
      'tasks': [
        {'id': '1', 'title': 'Serveur', 'done': true, 'due': null},
      ],
      'milestones': <Object?>[],
      'links': <Object?>[],
      'journal': <Object?>[],
    });
  });

  test('gives the milestones of a project', () async {
    final fakeServer = FakeServer();
    final projectId = fakeServer.addProject('Kokonotsu');
    fakeServer.addMilestonesBlock(projectId, [
      {
        'id': '1',
        'title': 'Version 1',
        'reached': false,
        'target': '2027-01-31',
      },
    ]);
    final connection = await connectTo(fakeServer);

    final result = await callTool(connection, 'get_project', {
      'project': 'Kokonotsu',
    });

    expect(resultJson(result), {
      'id': projectId,
      'name': 'Kokonotsu',
      'description': '',
      'progress_percent': 0,
      'tasks': <Object?>[],
      'milestones': [
        {
          'id': '1',
          'title': 'Version 1',
          'reached': false,
          'target': '2027-01-31',
        },
      ],
      'links': <Object?>[],
      'journal': <Object?>[],
    });
  });

  test('gives the journal of a project, newest entries first', () async {
    final fakeServer = FakeServer();
    final projectId = fakeServer.addProject('Kokonotsu');
    final firstEntry = {
      'id': '1',
      'title': 'Début',
      'text': '',
      'written_at': '2026-12-14T09:00:00.000Z',
    };
    final secondEntry = {
      'id': '2',
      'title': 'Serveur prêt',
      'text': 'La route de synchro marche.',
      'written_at': '2026-12-15T09:00:00.000Z',
    };
    fakeServer.addJournalBlock(projectId, [firstEntry, secondEntry]);
    final connection = await connectTo(fakeServer);

    final result = await callTool(connection, 'get_project', {
      'project': 'Kokonotsu',
    });

    final project = resultJson(result) as Map;
    expect(project['journal'], [secondEntry, firstEntry]);
  });

  test('creates a project', () async {
    final fakeServer = FakeServer();
    final connection = await connectTo(fakeServer);

    await callTool(connection, 'create_project', {'name': 'Essai'});

    expect(fakeServer.projects.single['name'], 'Essai');
  });

  test('reports an unknown project as a tool error', () async {
    final connection = await connectTo(FakeServer());

    final result = await callTool(connection, 'get_project', {
      'project': 'Inconnu',
    });

    expect(result.isError, isTrue);
    expect(resultText(result), 'Aucun projet « Inconnu ».');
  });

  test('creates a project with a description', () async {
    final fakeServer = FakeServer();
    final connection = await connectTo(fakeServer);

    final result = await callTool(connection, 'create_project', {
      'name': 'Essai',
      'description': 'Un projet pour essayer',
    });

    expect(
      (resultJson(result) as Map)['description'],
      'Un projet pour essayer',
    );
    expect(fakeServer.projects.single['description'], 'Un projet pour essayer');
  });
}
