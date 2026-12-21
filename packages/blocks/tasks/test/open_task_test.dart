import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';
import 'package:test/test.dart';

final createdAt = DateTime.utc(2026, 12, 14);

Project project(String name) {
  return Project(
    id: 'project-$name',
    name: name,
    createdAt: createdAt,
    updatedAt: createdAt,
  );
}

Block block(String id, String type, Map<String, Object?> data) {
  return Block(
    id: id,
    projectId: 'project-1',
    type: type,
    position: 0,
    schemaVersion: 1,
    data: data,
    updatedAt: createdAt,
  );
}

Map<String, Object?> taskData(
  String id,
  String title, {
  bool done = false,
  String? due,
}) {
  return {'id': id, 'title': title, 'done': done, 'due': due};
}

List<String> titlesOf(List<OpenTask> openTasks) {
  final titles = <String>[];
  for (final openTask in openTasks) {
    titles.add(openTask.task.title);
  }
  return titles;
}

void main() {
  test('keeps the tasks not done of every tasks block', () {
    final openTasks = openTasksOf(project('Kokonotsu'), [
      block('block-1', 'tasks', {
        'tasks': [
          taskData('1', 'Serveur', done: true),
          taskData('2', 'Widget'),
        ],
      }),
      block('block-2', 'journal', {'entries': <Object?>[]}),
      block('block-3', 'tasks', {
        'tasks': [taskData('1', 'Notifications')],
      }),
    ]);

    expect(titlesOf(openTasks), ['Widget', 'Notifications']);
    expect(openTasks.last.block.id, 'block-3');
    expect(openTasks.first.project.name, 'Kokonotsu');
  });

  test('puts the closest due dates first and undated tasks last', () {
    final tasks = openTasksOf(project('Kokonotsu'), [
      block('block-1', 'tasks', {
        'tasks': [
          taskData('1', 'Sans date'),
          taskData('2', 'Janvier', due: '2027-01-10'),
          taskData('3', 'Décembre', due: '2026-12-20'),
          taskData('4', 'Aussi sans date'),
        ],
      }),
    ]);

    expect(titlesOf(sortByUrgency(tasks)), [
      'Décembre',
      'Janvier',
      'Sans date',
      'Aussi sans date',
    ]);
  });

  test('keeps the starting order for the same due date', () {
    final tasks = openTasksOf(project('Kokonotsu'), [
      block('block-1', 'tasks', {
        'tasks': [
          taskData('1', 'Premier', due: '2026-12-20'),
          taskData('2', 'Avant', due: '2026-12-19'),
          taskData('3', 'Second', due: '2026-12-20'),
        ],
      }),
    ]);

    expect(titlesOf(sortByUrgency(tasks)), ['Avant', 'Premier', 'Second']);
  });
}
