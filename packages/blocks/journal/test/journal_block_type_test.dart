import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_journal_block/kokonotsu_journal_block.dart';
import 'package:test/test.dart';

void main() {
  const blockType = JournalBlockType();

  test('a new block has no entries', () {
    final data = blockType.createInitialData();

    expect(Journal.fromData(data).entries, isEmpty);
    expect(blockType.findDataError(data), isNull);
  });

  test('explains why data is invalid', () {
    expect(
      blockType.findDataError({'entries': 'none'}),
      'Field "entries" must be a list.',
    );
  });

  test('has no progress', () {
    final progress = blockType.computeProgress({
      'entries': [
        {
          'id': '1',
          'title': 'Start',
          'text': '',
          'written_at': '2026-12-14T09:00:00.000Z',
        },
      ],
    });

    expect(progress, isNull);
  });

  test('can be registered next to other block types', () {
    final registry = BlockRegistry();

    registry.register(blockType);

    expect(registry.find('journal'), same(blockType));
  });
}
