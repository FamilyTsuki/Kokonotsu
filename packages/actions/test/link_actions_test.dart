import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('adding a link creates the links block when needed', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');

    final change = await buildActions(server)
        .addLink('Kokonotsu', 'Dépôt', 'github.com/moi/kokonotsu');

    expect(change.project.id, projectId);
    expect(change.link.id, '1');
    expect(storedLinks(server, projectId).single, {
      'id': '1',
      'title': 'Dépôt',
      'url': 'https://github.com/moi/kokonotsu',
    });
  });

  test('refuses an invalid address', () async {
    final server = FakeServer();
    server.addProject('Kokonotsu');

    final adding = buildActions(server).addLink('Kokonotsu', 'Rien', '   ');

    await expectLater(adding, throwsA(isA<ActionException>()));
  });

  test('removes a link and gives it back', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addLinksBlock(projectId, [
      {'id': '1', 'title': 'Dépôt', 'url': 'https://github.com'},
      {'id': '2', 'title': 'Doc', 'url': 'https://dart.dev'},
    ]);

    final change = await buildActions(server).removeLink('Kokonotsu', '1');

    expect(change.link.title, 'Dépôt');
    expect(storedLinks(server, projectId), [
      {'id': '2', 'title': 'Doc', 'url': 'https://dart.dev'},
    ]);
  });

  test('explains that the link does not exist', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addLinksBlock(projectId, []);

    final removing = buildActions(server).removeLink('Kokonotsu', '7');

    await expectLater(
      removing,
      throwsA(
        isA<ActionException>().having(
          (error) => error.message,
          'message',
          'Aucun lien 7 dans Kokonotsu.',
        ),
      ),
    );
  });
}
