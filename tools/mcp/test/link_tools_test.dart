import 'package:kokonotsu_client/testing.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('adds a link', () async {
    final fakeServer = FakeServer();
    fakeServer.addProject('Kokonotsu');
    final connection = await connectTo(fakeServer);

    final result = await callTool(connection, 'add_link', {
      'project': 'Kokonotsu',
      'title': 'Dépôt',
      'url': 'github.com/moi/kokonotsu',
    });

    expect(resultJson(result), {
      'project': 'Kokonotsu',
      'link': {
        'id': '1',
        'title': 'Dépôt',
        'url': 'https://github.com/moi/kokonotsu',
      },
    });
  });

  test('removes a link', () async {
    final fakeServer = FakeServer();
    final projectId = fakeServer.addProject('Kokonotsu');
    fakeServer.addLinksBlock(projectId, [
      {'id': '1', 'title': 'Dépôt', 'url': 'https://github.com'},
    ]);
    final connection = await connectTo(fakeServer);

    final result = await callTool(connection, 'remove_link', {
      'project': 'Kokonotsu',
      'link_id': '1',
    });

    final link = (resultJson(result) as Map)['link'] as Map;
    expect(link['title'], 'Dépôt');
  });

  test('gives the links of a project', () async {
    final fakeServer = FakeServer();
    final projectId = fakeServer.addProject('Kokonotsu');
    fakeServer.addLinksBlock(projectId, [
      {'id': '1', 'title': 'Dépôt', 'url': 'https://github.com'},
    ]);
    final connection = await connectTo(fakeServer);

    final result = await callTool(connection, 'get_project', {
      'project': 'Kokonotsu',
    });

    expect((resultJson(result) as Map)['links'], [
      {'id': '1', 'title': 'Dépôt', 'url': 'https://github.com'},
    ]);
  });
}
