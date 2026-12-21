import 'package:kokonotsu_cli/kokonotsu_cli.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('adds a link with a title of several words', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');

    final run = await runAgainst(server, [
      'link',
      'add',
      'Kokonotsu',
      'github.com/moi/kokonotsu',
      'Dépôt',
      'du',
      'code',
    ]);

    expect(run.exitCode, successExitCode);
    expect(
      run.output,
      'Lien 1 ajouté à Kokonotsu : Dépôt du code '
      '(https://github.com/moi/kokonotsu)\n',
    );
    expect(storedLinks(server, projectId).single, {
      'id': '1',
      'title': 'Dépôt du code',
      'url': 'https://github.com/moi/kokonotsu',
    });
  });

  test('removes a link', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addLinksBlock(projectId, [
      {'id': '1', 'title': 'Dépôt', 'url': 'https://github.com'},
    ]);

    final run = await runAgainst(server, ['link', 'remove', 'Kokonotsu', '1']);

    expect(run.exitCode, successExitCode);
    expect(run.output, 'Lien 1 supprimé de Kokonotsu : Dépôt\n');
    expect(storedLinks(server, projectId), isEmpty);
  });

  test('needs an address and a title', () async {
    final server = FakeServer();
    server.addProject('Kokonotsu');

    final run = await runAgainst(server, [
      'link',
      'add',
      'Kokonotsu',
      'dart.dev',
    ]);

    expect(run.exitCode, usageExitCode);
  });

  test('shows the links of a project', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addLinksBlock(projectId, [
      {'id': '1', 'title': 'Dépôt', 'url': 'https://github.com'},
    ]);

    final run = await runAgainst(server, ['show', 'Kokonotsu']);

    expect(
      run.output,
      'Kokonotsu : —\n'
      'Aucune tâche.\n'
      'Liens :\n'
      '1  Dépôt  https://github.com\n',
    );
  });
}
