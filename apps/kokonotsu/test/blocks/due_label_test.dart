import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/blocks/tasks/due_label.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

const today = DueDate(2026, 12, 13);

void main() {
  test('shows the due date the french way', () {
    expect(formatDueDate(const DueDate(2026, 1, 5)), '05/01/2026');
  });

  test('a task not done after its due date is overdue', () {
    const task = Task(
      id: '1',
      title: 'CLI',
      done: false,
      due: DueDate(2026, 12, 12),
    );

    expect(isOverdue(task, today), isTrue);
  });

  test('a done task or a task due today is not overdue', () {
    const doneTask = Task(
      id: '1',
      title: 'CLI',
      done: true,
      due: DueDate(2026, 12, 12),
    );
    const dueToday = Task(id: '2', title: 'MCP', done: false, due: today);

    expect(isOverdue(doneTask, today), isFalse);
    expect(isOverdue(dueToday, today), isFalse);
  });
}
