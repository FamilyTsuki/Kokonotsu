import 'package:kokonotsu_core/kokonotsu_core.dart';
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

  test('a new task goes at the end with the next free id', () {
    final list = TaskList.fromData({
      'tasks': [taskData('1'), taskData('7'), taskData('ai-task')],
    });

    final updated = list.withNewTask('Écrire le README');

    expect(updated.tasks, hasLength(4));
    expect(updated.tasks.last.id, '8');
    expect(updated.tasks.last.title, 'Écrire le README');
    expect(updated.tasks.last.done, isFalse);
  });

  test('toggling a task only changes that task', () {
    final list = TaskList.fromData({
      'tasks': [taskData('1'), taskData('2', done: true)],
    });

    final updated = list.withTaskToggled('2');

    expect(updated.tasks.first.done, isFalse);
    expect(updated.tasks.last.done, isFalse);
    expect(list.tasks.last.done, isTrue);
  });

  test('finds a task by its id', () {
    final list = TaskList.fromData({
      'tasks': [taskData('1'), taskData('2')],
    });

    expect(list.findTask('2')?.id, '2');
    expect(list.findTask('3'), isNull);
  });

  test('marking a task as done keeps it done', () {
    final list = TaskList.fromData({
      'tasks': [taskData('1', done: true), taskData('2')],
    });

    final updated = list.withTaskDone('1', done: true);

    expect(updated.tasks.first.done, isTrue);
    expect(updated.tasks.last.done, isFalse);
  });

  test('a task can be marked as not done', () {
    final list = TaskList.fromData({
      'tasks': [taskData('1', done: true)],
    });

    final updated = list.withTaskDone('1', done: false);

    expect(updated.tasks.single.done, isFalse);
  });

  test('reads and writes the due date of a task', () {
    final data = {
      'tasks': [
        {'id': '1', 'title': 'CLI', 'done': false, 'due': '2026-12-20'},
      ],
    };

    final list = TaskList.fromData(data);

    expect(list.tasks.single.due, const DueDate(2026, 12, 20));
    expect(list.toData(), data);
  });

  test('a task without a due date keeps its data unchanged', () {
    final data = {
      'tasks': [taskData('1')],
    };

    expect(TaskList.fromData(data).toData(), data);
  });

  test('rejects an invalid due date', () {
    void read() {
      TaskList.fromData({
        'tasks': [
          {'id': '1', 'title': 'CLI', 'done': false, 'due': 'demain'},
        ],
      });
    }

    expect(read, throwsFormatException);
  });

  test('sets and removes the due date of a task', () {
    final list = TaskList.fromData({
      'tasks': [taskData('1')],
    });

    final withDue = list.withTaskDue('1', const DueDate(2026, 12, 20));
    final withoutDue = withDue.withTaskDue('1', null);

    expect(withDue.tasks.single.due, const DueDate(2026, 12, 20));
    expect(withoutDue.tasks.single.due, isNull);
  });

  test('checking a task keeps its due date', () {
    const list = TaskList([
      Task(id: '1', title: 'CLI', done: false, due: DueDate(2026, 12, 20)),
    ]);

    final toggled = list.withTaskToggled('1');
    final done = list.withTaskDone('1', done: true);

    expect(toggled.tasks.single.due, const DueDate(2026, 12, 20));
    expect(done.tasks.single.due, const DueDate(2026, 12, 20));
  });

  test('a new task can have a due date', () {
    final list = const TaskList([])
        .withNewTask('CLI', due: const DueDate(2026, 12, 20));

    expect(list.tasks.single.due, const DueDate(2026, 12, 20));
  });

  test('renaming a task keeps its state and due date', () {
    const list = TaskList([
      Task(id: '1', title: 'CLI', done: true, due: DueDate(2026, 12, 20)),
      Task(id: '2', title: 'MCP', done: false),
    ]);

    final renamed = list.withTaskTitle('1', 'CLI koko');

    expect(renamed.tasks.first.title, 'CLI koko');
    expect(renamed.tasks.first.done, isTrue);
    expect(renamed.tasks.first.due, const DueDate(2026, 12, 20));
    expect(renamed.tasks.last.title, 'MCP');
  });

  test('removes a task and keeps the others in order', () {
    const list = TaskList([
      Task(id: '1', title: 'CLI', done: false),
      Task(id: '2', title: 'MCP', done: false),
      Task(id: '3', title: 'App', done: false),
    ]);

    final remaining = list.withoutTask('2');

    expect(remaining.tasks, hasLength(2));
    expect(remaining.tasks.first.id, '1');
    expect(remaining.tasks.last.id, '3');
  });
}
