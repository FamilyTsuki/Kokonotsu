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
}
