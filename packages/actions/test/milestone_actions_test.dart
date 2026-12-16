import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('adding a milestone creates the milestones block when needed', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');

    final change = await buildActions(server).addMilestone(
      'Kokonotsu',
      'Version 1',
      target: const DueDate(2027, 1, 31),
    );

    expect(change.milestone.id, '1');
    expect(storedMilestones(server, projectId), [
      {
        'id': '1',
        'title': 'Version 1',
        'reached': false,
        'target': '2027-01-31',
      },
    ]);
  });

  test('adds milestones next to an existing tasks block', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addTasksBlock(projectId, []);

    await buildActions(server).addMilestone('Kokonotsu', 'Bêta');

    expect(server.blocksByProject[projectId], hasLength(2));
    expect(storedMilestones(server, projectId), [
      {'id': '1', 'title': 'Bêta', 'reached': false},
    ]);
  });

  test('marks a milestone as reached then not reached', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addMilestonesBlock(projectId, [
      {'id': '1', 'title': 'Prototype', 'reached': false},
    ]);
    final actions = buildActions(server);

    final reachedChange = await actions.setMilestoneReached(
      'Kokonotsu',
      '1',
      reached: true,
    );
    final reachedMilestones = List.of(storedMilestones(server, projectId));
    await actions.setMilestoneReached('Kokonotsu', '1', reached: false);

    expect(reachedChange.milestone.reached, isTrue);
    expect(reachedMilestones, [
      {'id': '1', 'title': 'Prototype', 'reached': true},
    ]);
    expect(storedMilestones(server, projectId), [
      {'id': '1', 'title': 'Prototype', 'reached': false},
    ]);
  });

  test('sets then removes the target date of a milestone', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addMilestonesBlock(projectId, [
      {'id': '1', 'title': 'Prototype', 'reached': false},
    ]);
    final actions = buildActions(server);

    final change = await actions.setMilestoneTarget(
      'Kokonotsu',
      '1',
      const DueDate(2027, 2, 1),
    );
    final targetMilestones = List.of(storedMilestones(server, projectId));
    await actions.setMilestoneTarget('Kokonotsu', '1', null);

    expect(change.milestone.target, const DueDate(2027, 2, 1));
    expect(targetMilestones, [
      {
        'id': '1',
        'title': 'Prototype',
        'reached': false,
        'target': '2027-02-01',
      },
    ]);
    expect(storedMilestones(server, projectId), [
      {'id': '1', 'title': 'Prototype', 'reached': false},
    ]);
  });

  test('fails on an unknown milestone', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addMilestonesBlock(projectId, []);

    await expectLater(
      buildActions(server).setMilestoneReached('Kokonotsu', '9', reached: true),
      throwsA(isA<ActionException>()),
    );
  });

  test('fails when the project has no milestones', () async {
    final server = FakeServer();
    server.addProject('Kokonotsu');

    await expectLater(
      buildActions(server).setMilestoneReached('Kokonotsu', '1', reached: true),
      throwsA(isA<ActionException>()),
    );
  });
}
