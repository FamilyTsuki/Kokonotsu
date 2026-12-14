import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

import '../../progress/date_json.dart';

Map<String, Object?> taskJson(Task task) {
  return {
    'id': task.id,
    'title': task.title,
    'done': task.done,
    'due': dateText(task.due),
  };
}
