import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_milestones_block/kokonotsu_milestones_block.dart';
import 'package:test/test.dart';

void main() {
  const blockType = MilestonesBlockType();

  test('a new block has no milestones', () {
    final data = blockType.createInitialData();

    expect(MilestoneList.fromData(data).milestones, isEmpty);
    expect(blockType.findDataError(data), isNull);
  });

  test('explains why data is invalid', () {
    expect(
      blockType.findDataError({'milestones': 3}),
      'Field "milestones" must be a list.',
    );
  });

  test('progress comes from the reached milestones', () {
    final progress = blockType.computeProgress({
      'milestones': [
        {'id': '1', 'title': 'Prototype', 'reached': true},
        {'id': '2', 'title': 'Release', 'reached': false},
      ],
    });

    expect(progress, 0.5);
  });

  test('can be registered next to other block types', () {
    final registry = BlockRegistry();

    registry.register(blockType);

    expect(registry.find('milestones'), same(blockType));
  });
}
