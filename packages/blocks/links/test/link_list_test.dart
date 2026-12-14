import 'package:kokonotsu_links_block/kokonotsu_links_block.dart';
import 'package:test/test.dart';

Map<String, Object?> linkData(String id, String title) {
  return {'id': id, 'title': title, 'url': 'https://example.org/$id'};
}

void main() {
  test('writes the same data it reads', () {
    final data = {
      'links': [linkData('1', 'Dépôt'), linkData('2', 'Maquettes')],
    };

    expect(LinkList.fromData(data).toData(), data);
  });

  test('rejects a link without an address', () {
    void read() {
      LinkList.fromData({
        'links': [
          {'id': '1', 'title': 'Dépôt'},
        ],
      });
    }

    expect(read, throwsFormatException);
  });

  test('a new link goes at the end with the next free id', () {
    final list = LinkList.fromData({
      'links': [linkData('1', 'Dépôt'), linkData('4', 'Doc')],
    });

    final updated = list.withNewLink(
      title: 'Maquettes',
      url: 'https://figma.com',
    );

    expect(updated.links.last.id, '5');
    expect(updated.links.last.title, 'Maquettes');
    expect(list.links, hasLength(2));
  });

  test('changes only one link', () {
    final list = LinkList.fromData({
      'links': [linkData('1', 'Dépôt'), linkData('2', 'Doc')],
    });

    final updated = list.withLinkChanged(
      '2',
      title: 'Documentation',
      url: 'https://docs.example.org',
    );

    expect(updated.findLink('2')!.title, 'Documentation');
    expect(updated.findLink('1')!.title, 'Dépôt');
  });

  test('removes a link', () {
    final list = LinkList.fromData({
      'links': [linkData('1', 'Dépôt'), linkData('2', 'Doc')],
    });

    expect(list.withoutLink('1').links.single.id, '2');
    expect(list.findLink('3'), isNull);
  });
}
