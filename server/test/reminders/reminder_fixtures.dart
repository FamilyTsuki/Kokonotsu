import 'package:kokonotsu_core/kokonotsu_core.dart';

final fixtureTime = DateTime.utc(2026, 12, 1);

Project buildProject(String id, String name) {
  return Project(
    id: id,
    name: name,
    createdAt: fixtureTime,
    updatedAt: fixtureTime,
  );
}

Map<String, Object?> taskData(
  String id,
  String title, {
  String? due,
  bool done = false,
}) {
  final data = <String, Object?>{'id': id, 'title': title, 'done': done};
  if (due != null) {
    data['due'] = due;
  }
  return data;
}

Block buildTasksBlock(
  String id,
  String projectId,
  List<Map<String, Object?>> tasks,
) {
  return Block(
    id: id,
    projectId: projectId,
    type: 'tasks',
    position: 0,
    schemaVersion: 1,
    data: {'tasks': tasks},
    updatedAt: fixtureTime,
  );
}
