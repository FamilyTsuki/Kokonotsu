import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';
import 'package:test/test.dart';

void main() {
  const blockType = TasksBlockType();

  test('a new block has no tasks', () {
    final data = blockType.createInitialData();

    expect(TaskList.fromData(data).tasks, isEmpty);
    expect(blockType.findDataError(data), isNull);
  });

  test('explains why data is invalid', () {
    expect(
      blockType.findDataError({'tasks': 3}),
      'Field "tasks" must be a list.',
    );
  });

  test('progress comes from the done tasks', () {
    final progress = blockType.computeProgress({
      'tasks': [
        {'id': '1', 'title': 'Serveur', 'done': true},
        {'id': '2', 'title': 'App', 'done': false},
      ],
    });

    expect(progress, 0.5);
  });

  test('can be registered next to other block types', () {
    final registry = BlockRegistry();

    registry.register(blockType);

    expect(registry.find('tasks'), same(blockType));
  });
}
