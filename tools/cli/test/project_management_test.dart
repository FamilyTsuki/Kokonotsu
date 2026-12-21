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
}
