import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

import '../../tools/date_json.dart';

Map<String, Object?> taskJson(Task task) {
  return {
    'id': task.id,
    'title': task.title,
    'done': task.done,
    'due': dateText(task.due),
  };
}

Map<String, Object?> taskChangeJson(TaskChange change) {
  return {'project': change.project.name, 'task': taskJson(change.task)};
}
