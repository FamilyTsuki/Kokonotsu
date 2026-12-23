import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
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

  test('describes a project found by its name', () async {
    final server = FakeServer();
    server.addProject('Kokonotsu');

    final project = await buildActions(server)
        .describeProject('kokonotsu', '  Suivi de projets  ');

    expect(project.description, 'Suivi de projets');
    expect(server.projects.single['description'], 'Suivi de projets');
  });

  test('refuses a description that is too long', () async {
    final server = FakeServer();
    server.addProject('Kokonotsu');

    final describing = buildActions(server)
        .describeProject('Kokonotsu', 'a' * (maxProjectDescriptionLength + 1));

    await expectLater(
      describing,
      throwsA(
        isA<ActionException>().having(
          (error) => error.message,
          'message',
          'La description dépasse 2000 caractères.',
        ),
      ),
    );
  });
}
