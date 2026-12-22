import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_journal_block/kokonotsu_journal_block.dart';
import 'package:kokonotsu_links_block/kokonotsu_links_block.dart';
import 'package:kokonotsu_milestones_block/kokonotsu_milestones_block.dart';
import 'package:kokonotsu_sync/kokonotsu_sync.dart';
import 'package:test/test.dart';

final date = DateTime.utc(2026, 12, 22);

void main() {
  test('deux étapes hors ligne se remplacent', () {
    final first = const MilestoneList([]).withNewMilestone('Téléphone');
    final second = const MilestoneList([]).withNewMilestone('PC');
    expect(first.milestones.single.id, second.milestones.single.id);
    final data = _merge('milestones', first.toData(), second.toData());
    expect(MilestoneList.fromData(data).milestones.single.title, 'PC');
  });

  test('deux liens hors ligne se remplacent', () {
    final first = const LinkList([])
        .withNewLink(title: 'Téléphone', url: 'https://example.org/a');
    final second = const LinkList([])
        .withNewLink(title: 'PC', url: 'https://example.org/b');
    expect(first.links.single.id, second.links.single.id);
    final data = _merge('links', first.toData(), second.toData());
    expect(LinkList.fromData(data).links.single.title, 'PC');
  });

  test('deux entrées hors ligne du journal se remplacent', () {
    final first = const Journal([])
        .withNewEntry(title: 'Téléphone', text: 'A', writtenAt: date);
    final second = const Journal([])
        .withNewEntry(title: 'PC', text: 'B', writtenAt: date);
    expect(first.entries.single.id, second.entries.single.id);
    final data = _merge('journal', first.toData(), second.toData());
    expect(Journal.fromData(data).entries.single.title, 'PC');
  });
}

Map<String, Object?> _merge(
  String type,
  Map<String, Object?> first,
  Map<String, Object?> second,
) {
  final block = Block(
    id: 'b',
    projectId: 'p',
    type: type,
    position: 0,
    schemaVersion: 1,
    data: first,
    updatedAt: date,
  );
  final later = block.withData(second, date.add(const Duration(seconds: 1)));
  return mergeBlock(block, later).value.data;
}
