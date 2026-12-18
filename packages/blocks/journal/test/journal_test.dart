import 'package:kokonotsu_journal_block/kokonotsu_journal_block.dart';
import 'package:test/test.dart';

final monday = DateTime.utc(2026, 12, 14, 9, 30);
final tuesday = DateTime.utc(2026, 12, 15, 18);

Map<String, Object?> entryData(String id, DateTime writtenAt) {
  return {
    'id': id,
    'title': 'Entry $id',
    'text': 'Text of entry $id',
    'written_at': writtenAt.toIso8601String(),
  };
}

void main() {
  test('reads entries from block data', () {
    final journal = Journal.fromData({
      'entries': [entryData('1', monday)],
    });

    final entry = journal.entries.single;
    expect(entry.id, '1');
    expect(entry.title, 'Entry 1');
    expect(entry.text, 'Text of entry 1');
    expect(entry.writtenAt, monday);
  });

  test('writes the same data it reads', () {
    final data = {
      'entries': [entryData('1', monday), entryData('2', tuesday)],
    };

    expect(Journal.fromData(data).toData(), data);
  });

  test('explains which entry is invalid', () {
    expect(
      () => Journal.fromData({
        'entries': [
          entryData('1', monday),
          {'id': '2', 'title': 'Oups', 'text': 3, 'written_at': ''},
        ],
      }),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          'Entry 1: field "text" must be a string.',
        ),
      ),
    );
  });

  test('refuses a date that cannot be read', () {
    expect(
      () => Journal.fromData({
        'entries': [
          {'id': '1', 'title': 'A', 'text': 'B', 'written_at': 'hier'},
        ],
      }),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          'Entry 0: field "written_at" must be an ISO 8601 date.',
        ),
      ),
    );
  });

  test('lists the newest entries first', () {
    final journal =
        Journal.fromData({
          'entries': [entryData('1', tuesday), entryData('2', monday)],
        }).withNewEntry(
          title: 'Later',
          text: '',
          writtenAt: tuesday.add(const Duration(hours: 1)),
        );

    final titles = <String>[];
    for (final entry in journal.newestFirst) {
      titles.add(entry.title);
    }
    expect(titles, ['Later', 'Entry 1', 'Entry 2']);
  });

  test('a new entry gets the next free id', () {
    final journal = Journal.fromData({
      'entries': [entryData('4', monday)],
    }).withNewEntry(title: 'Release', text: 'Version 1', writtenAt: tuesday);

    final newEntry = journal.entries.last;
    expect(newEntry.id, '5');
    expect(newEntry.title, 'Release');
    expect(newEntry.text, 'Version 1');
    expect(newEntry.writtenAt, tuesday);
  });

  test('changes the title and text of an entry but keeps its date', () {
    final journal = Journal.fromData({
      'entries': [entryData('1', monday)],
    }).withEntryChanged('1', title: 'New title', text: 'New text');

    final entry = journal.findEntry('1')!;
    expect(entry.title, 'New title');
    expect(entry.text, 'New text');
    expect(entry.writtenAt, monday);
  });

  test('removes an entry', () {
    final journal = Journal.fromData({
      'entries': [entryData('1', monday), entryData('2', tuesday)],
    }).withoutEntry('1');

    expect(journal.findEntry('1'), isNull);
    expect(journal.entries.single.id, '2');
  });
}
