import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

import '../blocks/tasks/task_json.dart';

Map<String, Object?> openTaskJson(OpenTask openTask) {
  return {
    'project': openTask.project.name,
    'project_id': openTask.project.id,
    'task': taskJson(openTask.task),
  };
}
