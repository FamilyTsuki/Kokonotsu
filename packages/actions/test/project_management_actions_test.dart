import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('renames a project found by its name', () async {
    final server = FakeServer();
    server.addProject('Kokonotsu');

    final project = await buildActions(server)
        .renameProject('kokonotsu', '  Kokonotsu 2  ');

    expect(project.name, 'Kokonotsu 2');
    expect(server.projects.single['name'], 'Kokonotsu 2');
  });

  test('refuses an empty name', () async {
    final server = FakeServer();
    server.addProject('Kokonotsu');

    final renaming = buildActions(server).renameProject('Kokonotsu', ' ');

    await expectLater(renaming, throwsA(isA<ActionException>()));
  });

  test('deletes a project', () async {
    final server = FakeServer();
    server.addProject('Kokonotsu');
    server.addProject('GLaDOS');

    final deleted = await buildActions(server).deleteProject('GLaDOS');

    expect(deleted.name, 'GLaDOS');
    final remaining = await buildActions(server).listProjects();
    expect(remaining.single.project.name, 'Kokonotsu');
  });
}
