import 'package:kokonotsu_client/testing.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('renames a project', () async {
    final fakeServer = FakeServer();
    fakeServer.addProject('Kokonotsu');
    final connection = await connectTo(fakeServer);

    final result = await callTool(connection, 'rename_project', {
      'project': 'Kokonotsu',
      'new_name': 'Suivi des projets',
    });

    expect((resultJson(result) as Map)['name'], 'Suivi des projets');
    expect(fakeServer.projects.single['name'], 'Suivi des projets');
  });

  test('deletes a project', () async {
    final fakeServer = FakeServer();
    fakeServer.addProject('Kokonotsu');
    final connection = await connectTo(fakeServer);

    final result = await callTool(connection, 'delete_project', {
      'project': 'Kokonotsu',
    });

    expect((resultJson(result) as Map)['deleted'], isTrue);
    expect(fakeServer.projects.single['deleted_at'], isNotNull);
  });

  test('sets then clears the description of a project', () async {
    final fakeServer = FakeServer();
    fakeServer.addProject('Kokonotsu');
    final connection = await connectTo(fakeServer);

    final result = await callTool(connection, 'set_project_description', {
      'project': 'Kokonotsu',
      'description': 'Suivi de mes projets',
    });
    final details = await callTool(connection, 'get_project', {
      'project': 'Kokonotsu',
    });
    await callTool(connection, 'set_project_description', {
      'project': 'Kokonotsu',
      'description': '',
    });

    expect((resultJson(result) as Map)['description'], 'Suivi de mes projets');
    expect((resultJson(details) as Map)['description'], 'Suivi de mes projets');
    expect(fakeServer.projects.single['description'], '');
  });
}
