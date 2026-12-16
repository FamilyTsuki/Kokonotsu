import 'package:kokonotsu_cli/kokonotsu_cli.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('adds a milestone with a target date', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');

    final run = await runAgainst(server, [
      'milestone',
      'add',
      '--target',
      '2027-01-31',
      'Kokonotsu',
      'Version',
      '1',
    ]);

    expect(run.exitCode, successExitCode);
    expect(run.output, 'Étape 1 ajoutée à Kokonotsu : Version 1\n');
    expect(storedMilestones(server, projectId), [
      {
        'id': '1',
        'title': 'Version 1',
        'reached': false,
        'target': '2027-01-31',
      },
    ]);
  });

  test('marks a milestone as reached then reopens it', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addMilestonesBlock(projectId, [
      {'id': '1', 'title': 'Prototype', 'reached': false},
    ]);

    final reachRun = await runAgainst(server, [
      'milestone',
      'reach',
      'Kokonotsu',
      '1',
    ]);
    final reachedMilestones = List.of(storedMilestones(server, projectId));
    final reopenRun = await runAgainst(server, [
      'milestone',
      'reopen',
      'Kokonotsu',
      '1',
    ]);

    expect(reachRun.output, 'Étape 1 atteinte : Prototype\n');
    expect(reachedMilestones, [
      {'id': '1', 'title': 'Prototype', 'reached': true},
    ]);
    expect(reopenRun.output, 'Étape 1 à atteindre : Prototype\n');
    expect(storedMilestones(server, projectId), [
      {'id': '1', 'title': 'Prototype', 'reached': false},
    ]);
  });

  test('sets then removes a target date', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addMilestonesBlock(projectId, [
      {'id': '1', 'title': 'Prototype', 'reached': false},
    ]);

    final setRun = await runAgainst(server, [
      'milestone',
      'target',
      'Kokonotsu',
      '1',
      '2027-02-01',
    ]);
    final removeRun = await runAgainst(server, [
      'milestone',
      'target',
      'Kokonotsu',
      '1',
      'aucune',
    ]);

    expect(setRun.output, 'Étape 1 prévue le 2027-02-01 : Prototype\n');
    expect(removeRun.output, 'Étape 1 sans date cible : Prototype\n');
    expect(storedMilestones(server, projectId), [
      {'id': '1', 'title': 'Prototype', 'reached': false},
    ]);
  });

  test('fails when the project has no milestones', () async {
    final server = FakeServer();
    server.addProject('Kokonotsu');

    final run = await runAgainst(server, [
      'milestone',
      'reach',
      'Kokonotsu',
      '1',
    ]);

    expect(run.exitCode, failureExitCode);
    expect(run.errors, 'Le projet « Kokonotsu » n\'a pas d\'étapes.\n');
  });

  test('rejects a badly written target date', () async {
    final server = FakeServer();
    server.addProject('Kokonotsu');

    final run = await runAgainst(server, [
      'milestone',
      'add',
      '--target',
      'demain',
      'Kokonotsu',
      'Bêta',
    ]);

    expect(run.exitCode, usageExitCode);
    expect(run.errors, contains('Date « demain » invalide'));
  });
}
