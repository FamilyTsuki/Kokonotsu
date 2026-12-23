import 'package:kokonotsu_client/testing.dart';
import 'package:test/test.dart';

import 'support.dart';

const _tool = 'create_project_plan';
const _plan = <String, Object?>{
  'name': ' Potager ',
  'milestones': [
    {'title': 'Semis', 'target': '2027-03-15'},
  ],
  'tasks': [
    {'title': 'Acheter les graines', 'due': '2027-03-10'},
    {'title': 'Préparer la terre'},
  ],
  'notes': [
    {'text': 'Garder les graines', 'kind': 'idea'},
    {'text': 'Bacs en bois'},
  ],
};

void main() {
  test('prévisualise par défaut, même sans connexion à l’API', () async {
    final server = FakeServer()..offline = true;
    final result = await callTool(await connectTo(server), _tool, _plan);
    final preview = resultJson(result) as Map;
    expect(preview['created'], false);
    expect(preview.containsKey('id'), false);
    expect(preview['name'], 'Potager');
    expect(preview['tasks'], _plan['tasks']);
    expect(preview['milestones'], _plan['milestones']);
    expect(server.syncRequests, isEmpty);
  });

  test('une seule écriture vérifiable par get_project et list_notes', () async {
    final server = FakeServer()..addProject('Autre');
    final connection = await connectTo(server);
    final result = await callTool(connection, _tool, {
      ..._plan,
      'confirmed': true,
    });
    expect(result.isError, isNot(true), reason: resultText(result));
    final saved = resultJson(result) as Map;
    expect(saved['created'], true);
    expect(server.syncRequests, hasLength(1));
    expect(server.projects, hasLength(2));
    final query = {'project': saved['id']};
    final project =
        resultJson(await callTool(connection, 'get_project', query)) as Map;
    expect(project['tasks'], saved['tasks']);
    expect(project['milestones'], saved['milestones']);
    expect(((project['tasks'] as List).first as Map)['due'], '2027-03-10');
    expect(
      ((project['milestones'] as List).single as Map)['target'],
      '2027-03-15',
    );
    final notes = resultJson(
      await callTool(connection, 'list_notes', {...query, 'status': 'filed'}),
    ) as List;
    expect(notes, hasLength(2));
    expect((notes.first as Map)['kind'], 'idea');
    expect((notes.last as Map)['kind'], 'note');
    final repeat = await callTool(connection, _tool, {
      ..._plan,
      'name': 'potager',
      'confirmed': true,
    });
    expect(repeat.isError, true);
    expect(server.syncRequests, hasLength(1));
  });

  test('ne crée pas de bloc vide pour un projet de notes', () async {
    final server = FakeServer();
    final result = await callTool(await connectTo(server), _tool, {
      'name': 'Maison',
      'notes': _plan['notes'],
      'confirmed': true,
    });
    expect(result.isError, isNot(true));
    expect(server.syncRequests.single['blocks'], isEmpty);
    expect(server.notes, hasLength(2));
  });

  test('aucune écriture si le dernier élément est invalide', () async {
    final server = FakeServer();
    final connection = await connectTo(server);
    for (final invalid in <Map<String, Object?>>[
      {'name': '  '},
      {
        'tasks': [
          {'title': 'A'},
          {'title': 'B', 'due': '2027-02-29'},
        ],
      },
      {
        'milestones': [
          {'title': '  '},
        ],
      },
      {
        'notes': [
          {'text': 'Test', 'kind': 'inconnu'},
        ],
      },
      {
        'notes': [
          {'text': '  '},
        ],
      },
      {
        'notes': ['texte'],
      },
      {'tasks': {}},
      {
        'tasks': [
          {'title': 'A', 'target': '2027-01-03'},
        ],
      },
      {'confirmed': 'true'},
      {'tasks': [], 'notes': [], 'milestones': []},
    ]) {
      final result = await callTool(connection, _tool, {
        ..._plan,
        'confirmed': true,
        ...invalid,
      });
      expect(result.isError, true, reason: invalid.toString());
    }
    expect(server.syncRequests, isEmpty);
    expect(server.projects, isEmpty);
  });

  test('garde la description du plan', () async {
    final server = FakeServer();
    final connection = await connectTo(server);

    final result = await callTool(connection, _tool, {
      ..._plan,
      'description': 'Un potager sur le balcon',
      'confirmed': true,
    });

    expect(result.isError, isNot(true), reason: resultText(result));
    expect(
      (resultJson(result) as Map)['description'],
      'Un potager sur le balcon',
    );
    expect(server.projects.single['description'], 'Un potager sur le balcon');
  });
}
