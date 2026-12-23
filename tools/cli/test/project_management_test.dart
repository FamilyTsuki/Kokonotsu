import 'package:kokonotsu_cli/kokonotsu_cli.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('renames a project with a name of several words', () async {
    final server = FakeServer();
    server.addProject('Kokonotsu');

    final run = await runAgainst(server, [
      'rename',
      'Kokonotsu',
      'Suivi',
      'des',
      'projets',
    ]);

    expect(run.exitCode, successExitCode);
    expect(run.output, 'Projet renommé : Suivi des projets\n');
    expect(server.projects.single['name'], 'Suivi des projets');
  });

  test('needs a new name', () async {
    final server = FakeServer();
    server.addProject('Kokonotsu');

    final run = await runAgainst(server, ['rename', 'Kokonotsu']);

    expect(run.exitCode, usageExitCode);
  });

  test('deletes a project', () async {
    final server = FakeServer();
    server.addProject('Kokonotsu');

    final run = await runAgainst(server, ['delete', 'Kokonotsu']);

    expect(run.exitCode, successExitCode);
    expect(run.output, 'Projet supprimé : Kokonotsu\n');
    expect(server.projects.single['deleted_at'], isNotNull);
  });

  test('describes a project with a text of several words', () async {
    final server = FakeServer();
    server.addProject('Kokonotsu');

    final run = await runAgainst(server, [
      'describe',
      'Kokonotsu',
      'Suivi',
      'de',
      'projets',
    ]);

    expect(run.exitCode, successExitCode);
    expect(run.output, 'Description de Kokonotsu mise à jour.\n');
    expect(server.projects.single['description'], 'Suivi de projets');
  });

  test('a dash clears the description', () async {
    final server = FakeServer();
    server.addProject('Kokonotsu');

    final run = await runAgainst(server, ['describe', 'Kokonotsu', '-']);

    expect(run.exitCode, successExitCode);
    expect(run.output, 'Description de Kokonotsu vidée.\n');
    expect(server.projects.single['description'], '');
  });

  test('needs a description', () async {
    final server = FakeServer();
    server.addProject('Kokonotsu');

    final run = await runAgainst(server, ['describe', 'Kokonotsu']);

    expect(run.exitCode, usageExitCode);
  });
}
