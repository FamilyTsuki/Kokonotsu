import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/widget/widget_summary.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';

import '../support/test_app.dart';

final updatedAt = DateTime.utc(2026, 12, 13);

Block tasksBlock(String id, List<bool> doneStates) {
  final tasks = <Map<String, Object?>>[];
  for (var index = 0; index < doneStates.length; index++) {
    tasks.add({
      'id': '$index',
      'title': 'Task $index',
      'done': doneStates[index],
    });
  }
  return Block(
    id: id,
    projectId: 'project-1',
    type: 'tasks',
    position: 0,
    schemaVersion: 1,
    data: {'tasks': tasks},
    updatedAt: updatedAt,
  );
}

void main() {
  final project = Project(
    id: 'project-1',
    name: 'Kokonotsu',
    createdAt: updatedAt,
    updatedAt: updatedAt,
  );

  test('counts the tasks of every tasks block', () {
    final summary = summarizeProject(project, [
      tasksBlock('a', [true, false]),
      tasksBlock('b', [true, true, false]),
    ], buildRegistry());

    expect(summary.tasksDone, 3);
    expect(summary.tasksTotal, 5);
    expect(summary.name, 'Kokonotsu');
  });

  test('a project without blocks has no progress and no tasks', () {
    final summary = summarizeProject(project, [], buildRegistry());

    expect(summary.progress, isNull);
    expect(summary.tasksTotal, 0);
  });

  test('turns into the json read by the android widget', () {
    final summary = summarizeProject(project, [
      tasksBlock('a', [true, false]),
    ], buildRegistry());

    expect(summary.toJson(), {
      'id': 'project-1',
      'name': 'Kokonotsu',
      'progress': 0.5,
      'tasks_done': 1,
      'tasks_total': 2,
    });
  });
}
