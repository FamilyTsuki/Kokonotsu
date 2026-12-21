import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_links_block/kokonotsu_links_block.dart';
import 'package:test/test.dart';

void main() {
  const blockType = LinksBlockType();

  test('a new block has no links', () {
    final data = blockType.createInitialData();

    expect(LinkList.fromData(data).links, isEmpty);
    expect(blockType.findDataError(data), isNull);
  });

  test('explains why data is invalid', () {
    expect(
      blockType.findDataError({'links': 'none'}),
      'Field "links" must be a list.',
    );
  });

  test('has no progress', () {
    final progress = blockType.computeProgress({
      'links': [
        {'id': '1', 'title': 'Dépôt', 'url': 'https://github.com'},
      ],
    });

    expect(progress, isNull);
  });

  test('can be registered next to other block types', () {
    final registry = BlockRegistry();

    registry.register(blockType);

    expect(registry.find('links'), same(blockType));
  });
}
