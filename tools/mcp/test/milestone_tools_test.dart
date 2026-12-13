import 'package:kokonotsu_client/testing.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('adds a milestone with a target date', () async {
    final fakeServer = FakeServer();
    fakeServer.addProject('Kokonotsu');
    final connection = await connectTo(fakeServer);

    final result = await callTool(connection, 'add_milestone', {
      'project': 'Kokonotsu',
      'title': 'Version 1',
      'target': '2027-01-31',
    });

    expect(resultJson(result), {
      'project': 'Kokonotsu',
      'milestone': {
        'id': '1',
        'title': 'Version 1',
        'reached': false,
        'target': '2027-01-31',
      },
    });
  });

  test('reaches then reopens a milestone', () async {
    final fakeServer = FakeServer();
    final projectId = fakeServer.addProject('Kokonotsu');
    fakeServer.addMilestonesBlock(projectId, [
      {'id': '1', 'title': 'Prototype', 'reached': false},
    ]);
    final connection = await connectTo(fakeServer);
    final arguments = {'project': 'Kokonotsu', 'milestone_id': '1'};

    final reached = await callTool(connection, 'reach_milestone', arguments);
    final reopened = await callTool(connection, 'reopen_milestone', arguments);

    expect(resultJson(reached), {
      'project': 'Kokonotsu',
      'milestone': {
        'id': '1',
        'title': 'Prototype',
        'reached': true,
        'target': null,
      },
    });
    expect(resultJson(reopened), {
      'project': 'Kokonotsu',
      'milestone': {
        'id': '1',
        'title': 'Prototype',
        'reached': false,
        'target': null,
      },
    });
  });

  test('removes the target date with an empty date', () async {
    final fakeServer = FakeServer();
    final projectId = fakeServer.addProject('Kokonotsu');
    fakeServer.addMilestonesBlock(projectId, [
      {
        'id': '1',
        'title': 'Prototype',
        'reached': false,
        'target': '2027-01-31',
      },
    ]);
    final connection = await connectTo(fakeServer);

    final result = await callTool(connection, 'set_milestone_target', {
      'project': 'Kokonotsu',
      'milestone_id': '1',
      'target': '',
    });

    expect(resultJson(result), {
      'project': 'Kokonotsu',
      'milestone': {
        'id': '1',
        'title': 'Prototype',
        'reached': false,
        'target': null,
      },
    });
  });

  test('reports a project without milestones as a tool error', () async {
    final fakeServer = FakeServer();
    fakeServer.addProject('Kokonotsu');
    final connection = await connectTo(fakeServer);

    final result = await callTool(connection, 'reach_milestone', {
      'project': 'Kokonotsu',
      'milestone_id': '1',
    });

    expect(result.isError, isTrue);
    expect(resultText(result), 'Le projet « Kokonotsu » n\'a pas d\'étapes.');
  });
}
