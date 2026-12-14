import 'package:kokonotsu_client/testing.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('writes a journal entry', () async {
    final fakeServer = FakeServer();
    fakeServer.addProject('Kokonotsu');
    final connection = await connectTo(fakeServer);

    final result = await callTool(connection, 'write_journal_entry', {
      'project': 'Kokonotsu',
      'title': 'Synchro finie',
      'text': 'Le widget lit la copie locale.',
    });

    final change = resultJson(result) as Map;
    final entry = change['entry'] as Map;
    expect(change['project'], 'Kokonotsu');
    expect(entry['id'], '1');
    expect(entry['title'], 'Synchro finie');
    expect(entry['text'], 'Le widget lit la copie locale.');
    expect(DateTime.tryParse(entry['written_at'] as String), isNotNull);
  });

  test('the text of an entry is optional', () async {
    final fakeServer = FakeServer();
    fakeServer.addProject('Kokonotsu');
    final connection = await connectTo(fakeServer);

    final result = await callTool(connection, 'write_journal_entry', {
      'project': 'Kokonotsu',
      'title': 'Début',
    });

    final entry = (resultJson(result) as Map)['entry'] as Map;
    expect(entry['text'], '');
  });
}
