import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/projects/task_tally.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';

Block tasksBlock(List<bool> doneStates) {
  final tasks = <Map<String, Object?>>[];
  for (var index = 0; index < doneStates.length; index++) {
    tasks.add({
      'id': '$index',
      'title': 'Tâche $index',
      'done': doneStates[index],
    });
  }
  return Block(
    id: 'block',
    projectId: 'project',
    type: 'tasks',
    position: 0,
    schemaVersion: 1,
    data: {'tasks': tasks},
    updatedAt: DateTime.utc(2026, 12, 22),
  );
}

void main() {
  test('counts done tasks over all tasks blocks', () {
    final tally = TaskTally.fromBlocks([
      tasksBlock([true, false, true]),
      tasksBlock([true, false]),
    ]);

    expect(tally.done, 3);
    expect(tally.total, 5);
    expect(tally.label, '3 tâches sur 5');
  });

  test('writes one task in the singular', () {
    final tally = TaskTally.fromBlocks([
      tasksBlock([true, false]),
    ]);

    expect(tally.label, '1 tâche sur 2');
  });

  test('says when a project has no task', () {
    expect(TaskTally.fromBlocks([]).label, 'Aucune tâche');
  });
}
