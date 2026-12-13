import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_sync/kokonotsu_sync.dart';
import 'package:test/test.dart';

final monday = DateTime.utc(2026, 12, 14);
final tuesday = DateTime.utc(2026, 12, 15);
final wednesday = DateTime.utc(2026, 12, 16);

Block buildBlock({
  required int position,
  required DateTime positionUpdatedAt,
  required Map<String, Object?> data,
  required DateTime dataUpdatedAt,
}) {
  return Block(
    id: 'block-1',
    projectId: 'project-1',
    type: 'tasks',
    position: position,
    schemaVersion: 1,
    data: data,
    updatedAt: latestOf(positionUpdatedAt, dataUpdatedAt),
    positionUpdatedAt: positionUpdatedAt,
    dataUpdatedAt: dataUpdatedAt,
  );
}

void main() {
  test('keeps the most recent value of each field', () {
    final stored = buildBlock(
      position: 0,
      positionUpdatedAt: tuesday,
      data: {'tasks': []},
      dataUpdatedAt: monday,
    );
    final incoming = buildBlock(
      position: 3,
      positionUpdatedAt: monday,
      data: {
        'tasks': [
          {'id': '1', 'title': 'Synchro', 'done': false},
        ],
      },
      dataUpdatedAt: wednesday,
    );

    final merge = mergeBlock(stored, incoming);

    expect(merge.changed, isTrue);
    expect(merge.value.position, 0);
    expect(merge.value.positionUpdatedAt, tuesday);
    expect(merge.value.data, incoming.data);
    expect(merge.value.dataUpdatedAt, wednesday);
    expect(merge.value.updatedAt, wednesday);
  });

  test('older fields change nothing', () {
    final stored = buildBlock(
      position: 0,
      positionUpdatedAt: tuesday,
      data: {'tasks': []},
      dataUpdatedAt: tuesday,
    );
    final incoming = buildBlock(
      position: 2,
      positionUpdatedAt: monday,
      data: {'tasks': []},
      dataUpdatedAt: monday,
    );

    final merge = mergeBlock(stored, incoming);

    expect(merge.changed, isFalse);
    expect(merge.value, same(stored));
  });

  test('a deletion wins and keeps the stored data', () {
    final stored = buildBlock(
      position: 0,
      positionUpdatedAt: monday,
      data: {'tasks': []},
      dataUpdatedAt: wednesday,
    );
    final incoming = buildBlock(
      position: 0,
      positionUpdatedAt: monday,
      data: {'tasks': []},
      dataUpdatedAt: monday,
    ).delete(tuesday);

    final merge = mergeBlock(stored, incoming);

    expect(merge.changed, isTrue);
    expect(merge.value.deletedAt, tuesday);
    expect(merge.value.dataUpdatedAt, wednesday);
  });

  test('a deleted block stays deleted', () {
    final stored = buildBlock(
      position: 0,
      positionUpdatedAt: monday,
      data: {'tasks': []},
      dataUpdatedAt: monday,
    ).delete(tuesday);
    final incoming = buildBlock(
      position: 1,
      positionUpdatedAt: wednesday,
      data: {'tasks': []},
      dataUpdatedAt: monday,
    );

    final merge = mergeBlock(stored, incoming);

    expect(merge.value.isDeleted, isTrue);
    expect(merge.value.position, 1);
  });
}
