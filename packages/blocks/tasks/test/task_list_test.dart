import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';
import 'package:test/test.dart';

Map<String, Object?> taskData(String id, {bool done = false}) {
  return {'id': id, 'title': 'Task $id', 'done': done};
}

void main() {
  test('reads tasks from block data', () {
    final list = TaskList.fromData({
      'tasks': [taskData('1'), taskData('2', done: true)],
    });

    expect(list.tasks, hasLength(2));
    expect(list.tasks.last.title, 'Task 2');
    expect(list.tasks.last.done, isTrue);
  });

  test('writes the same data it reads', () {
    final data = {
      'tasks': [taskData('1'), taskData('2', done: true)],
    };

    expect(TaskList.fromData(data).toData(), data);
  });

  test('progress is the share of done tasks', () {
    final list = TaskList.fromData({
      'tasks': [
        taskData('1', done: true),
        taskData('2'),
        taskData('3'),
        taskData('4', done: true),
      ],
    });

    expect(list.doneCount, 2);
    expect(list.progress, 0.5);
  });

  test('an empty list has no progress', () {
    expect(TaskList.fromData({'tasks': []}).progress, isNull);
  });

  test('rejects data without a task list', () {
    void read() {
      TaskList.fromData({'tasks': 'nope'});
    }

    expect(read, throwsFormatException);
  });

  test('rejects a task without a boolean done field', () {
    void read() {
      TaskList.fromData({
        'tasks': [
          {'id': '1', 'title': 'Task 1', 'done': 'yes'},
        ],
      });
    }

    expect(read, throwsFormatException);
  });
}
