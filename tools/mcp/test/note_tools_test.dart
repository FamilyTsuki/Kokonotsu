import 'package:kokonotsu_client/testing.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('ajouter, ranger et filtrer les notes', () async {
    final server = FakeServer();
    final project = server.addProject('Maison');
    final connection = await connectTo(server);
    final added = resultJson(
      await callTool(connection, 'add_note', {
        'text': 'Réparer',
        'kind': 'idea',
      }),
    ) as Map;
    expect(added['status'], 'inbox');
    final filed = resultJson(
      await callTool(connection, 'file_note', {
        'id': added['id'],
        'project': 'Maison',
      }),
    ) as Map;
    expect(filed['project_id'], project);
    final list = resultJson(
      await callTool(connection, 'list_notes', {
        'project': project,
        'status': 'filed',
      }),
    ) as List;
    expect(list.single, filed);
    expect(
      resultJson(await callTool(connection, 'list_notes', {'status': 'inbox'})),
      isEmpty,
    );
  });

  test('rejette un type inconnu', () async {
    final server = FakeServer();
    final result = await callTool(await connectTo(server), 'add_note', {
      'text': 'Essai',
      'kind': 'invalid',
    });
    expect(result.isError, isTrue);
    expect(server.notes, isEmpty);
  });
}
