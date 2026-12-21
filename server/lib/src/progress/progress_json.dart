import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_journal_block/kokonotsu_journal_block.dart';
import 'package:kokonotsu_links_block/kokonotsu_links_block.dart';
import 'package:kokonotsu_milestones_block/kokonotsu_milestones_block.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

Map<String, Object?> taskJson(Task task) {
  return {
    'id': task.id,
    'title': task.title,
    'done': task.done,
    'due': _dateText(task.due),
  };
}

Map<String, Object?> milestoneJson(Milestone milestone) {
  return {
    'id': milestone.id,
    'title': milestone.title,
    'reached': milestone.reached,
    'target': _dateText(milestone.target),
  };
}

Map<String, Object?> journalEntryJson(JournalEntry entry) {
  return entry.toData();
}

Map<String, Object?> linkJson(Link link) {
  return link.toData();
}

String? _dateText(DueDate? date) {
  if (date == null) {
    return null;
  }
  return date.toIso();
}
