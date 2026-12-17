import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:test/test.dart';

void main() {
  final updatedAt = DateTime.utc(2026, 12, 2, 18, 30);

  test('a block survives a round trip through json', () {
    final block = Block(
      id: 'block-1',
      projectId: 'project-1',
      type: 'tasks',
      position: 2,
      schemaVersion: 1,
      data: {'title': 'Serveur', 'done': 3},
      updatedAt: updatedAt,
    );

    final restored = Block.fromJson(block.toJson());

    expect(restored.id, 'block-1');
    expect(restored.projectId, 'project-1');
    expect(restored.type, 'tasks');
    expect(restored.position, 2);
    expect(restored.schemaVersion, 1);
    expect(restored.data, {'title': 'Serveur', 'done': 3});
    expect(restored.updatedAt, updatedAt);
    expect(restored.isDeleted, isFalse);
  });

  test('a block with a deletion date is deleted', () {
    final block = Block(
      id: 'block-1',
      projectId: 'project-1',
      type: 'tasks',
      position: 0,
      schemaVersion: 1,
      data: {},
      updatedAt: updatedAt,
      deletedAt: updatedAt,
    );

    expect(Block.fromJson(block.toJson()).isDeleted, isTrue);
  });

  test('keeps the date of each field through json', () {
    final block = Block(
      id: 'block-1',
      projectId: 'project-1',
      type: 'tasks',
      position: 0,
      schemaVersion: 1,
      data: {},
      updatedAt: updatedAt,
      positionUpdatedAt: DateTime.utc(2026, 12, 1),
      dataUpdatedAt: updatedAt,
    );

    final restored = Block.fromJson(block.toJson());

    expect(restored.positionUpdatedAt, DateTime.utc(2026, 12, 1));
    expect(restored.dataUpdatedAt, updatedAt);
  });

  test('a block without field dates uses its modification date', () {
    final json = Block(
      id: 'block-1',
      projectId: 'project-1',
      type: 'tasks',
      position: 0,
      schemaVersion: 1,
      data: {},
      updatedAt: updatedAt,
    ).toJson();
    json.remove('position_updated_at');
    json.remove('data_updated_at');

    final restored = Block.fromJson(json);

    expect(restored.positionUpdatedAt, updatedAt);
    expect(restored.dataUpdatedAt, updatedAt);
  });

  group('changes', () {
    final changedAt = DateTime.utc(2026, 12, 3);
    final block = Block(
      id: 'block-1',
      projectId: 'project-1',
      type: 'tasks',
      position: 0,
      schemaVersion: 1,
      data: {'done': 1},
      updatedAt: updatedAt,
    );

    test('replacing the data updates the modification date', () {
      final changed = block.withData({'done': 2}, changedAt);

      expect(changed.data, {'done': 2});
      expect(changed.updatedAt, changedAt);
      expect(changed.dataUpdatedAt, changedAt);
      expect(changed.positionUpdatedAt, updatedAt);
      expect(changed.position, 0);
    });

    test('moving the block keeps its data', () {
      final changed = block.withPosition(3, changedAt);

      expect(changed.position, 3);
      expect(changed.data, {'done': 1});
      expect(changed.updatedAt, changedAt);
      expect(changed.positionUpdatedAt, changedAt);
      expect(changed.dataUpdatedAt, updatedAt);
    });

    test('deleting the block marks it as deleted', () {
      final deleted = block.delete(changedAt);

      expect(deleted.isDeleted, isTrue);
      expect(deleted.deletedAt, changedAt);
      expect(deleted.updatedAt, changedAt);
    });
  });
}
