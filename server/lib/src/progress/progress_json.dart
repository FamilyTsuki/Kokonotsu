import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

Map<String, Object?> taskJson(Task task) {
  return {
    'id': task.id,
    'title': task.title,
    'done': task.done,
    'due': _dateText(task.due),
  };
}

String? _dateText(DueDate? date) {
  if (date == null) {
    return null;
  }
  return date.toIso();
}
