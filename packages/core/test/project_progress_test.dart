import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:test/test.dart';

import 'support/fake_block_type.dart';

Block buildBlock(String type, double progress, {bool deleted = false}) {
  final updatedAt = DateTime.utc(2026, 12, 1);
  DateTime? deletedAt;
  if (deleted) {
    deletedAt = updatedAt;
  }
  return Block(
    id: 'block-$type-$progress',
    projectId: 'project-1',
    type: type,
    position: 0,
    schemaVersion: 1,
    data: {progressKey: progress},
    updatedAt: updatedAt,
    deletedAt: deletedAt,
  );
}

void main() {
  final registry = BlockRegistry();
  registry.register(FakeBlockType('tasks'));
  registry.register(FakeBlockType('milestones'));
  registry.register(FakeBlockType('journal', measuresProgress: false));

  test('averages the progress of measured blocks', () {
    final blocks = [buildBlock('tasks', 0.5), buildBlock('milestones', 1.0)];

    expect(computeProjectProgress(blocks, registry), 0.75);
  });

  test('ignores blocks that do not measure progress', () {
    final blocks = [buildBlock('tasks', 0.4), buildBlock('journal', 0.0)];

    expect(computeProjectProgress(blocks, registry), 0.4);
  });

  test('ignores deleted blocks', () {
    final blocks = [
      buildBlock('tasks', 0.2),
      buildBlock('milestones', 1.0, deleted: true),
    ];

    expect(computeProjectProgress(blocks, registry), 0.2);
  });

  test('ignores blocks of an unknown type', () {
    final blocks = [buildBlock('tasks', 0.6), buildBlock('unknown', 0.0)];

    expect(computeProjectProgress(blocks, registry), 0.6);
  });

  test('has no progress when no block measures it', () {
    final blocks = [buildBlock('journal', 0.0)];

    expect(computeProjectProgress(blocks, registry), isNull);
  });
}
