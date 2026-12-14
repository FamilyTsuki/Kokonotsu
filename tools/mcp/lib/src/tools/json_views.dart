import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_journal_block/kokonotsu_journal_block.dart';
import 'package:kokonotsu_links_block/kokonotsu_links_block.dart';
import 'package:kokonotsu_milestones_block/kokonotsu_milestones_block.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

const _percentFactor = 100;

/// Avancement en pourcentage entier, ou `null` si rien n'est mesuré.
int? progressPercent(double? progress) {
  if (progress == null) {
    return null;
  }
  return (progress * _percentFactor).round();
}

Map<String, Object?> projectSummaryJson(ProjectSummary summary) {
  return {
    'id': summary.project.id,
    'name': summary.project.name,
    'progress_percent': progressPercent(summary.progress),
  };
}

Map<String, Object?> projectDetailsJson(ProjectDetails details) {
  final tasks = <Map<String, Object?>>[];
  for (final task in readTasks(details.blocks)) {
    tasks.add(taskJson(task));
  }
  final milestones = <Map<String, Object?>>[];
  for (final milestone in readMilestones(details.blocks)) {
    milestones.add(milestoneJson(milestone));
  }
  final journal = <Map<String, Object?>>[];
  for (final entry in readJournal(details.blocks)) {
    journal.add(journalEntryJson(entry));
  }
  final links = <Map<String, Object?>>[];
  for (final link in readLinks(details.blocks)) {
    links.add(linkJson(link));
  }
  return {
    'id': details.project.id,
    'name': details.project.name,
    'progress_percent': progressPercent(details.progress),
    'tasks': tasks,
    'milestones': milestones,
    'links': links,
    'journal': journal,
  };
}

Map<String, Object?> taskJson(Task task) {
  return {
    'id': task.id,
    'title': task.title,
    'done': task.done,
    'due': _dateText(task.due),
  };
}

Map<String, Object?> openTaskJson(OpenTask openTask) {
  return {
    'project': openTask.project.name,
    'project_id': openTask.project.id,
    'task': taskJson(openTask.task),
  };
}

Map<String, Object?> taskChangeJson(TaskChange change) {
  return {'project': change.project.name, 'task': taskJson(change.task)};
}

Map<String, Object?> milestoneJson(Milestone milestone) {
  return {
    'id': milestone.id,
    'title': milestone.title,
    'reached': milestone.reached,
    'target': _dateText(milestone.target),
  };
}

Map<String, Object?> milestoneChangeJson(MilestoneChange change) {
  return {
    'project': change.project.name,
    'milestone': milestoneJson(change.milestone),
  };
}

Map<String, Object?> journalEntryJson(JournalEntry entry) {
  return {
    'id': entry.id,
    'title': entry.title,
    'text': entry.text,
    'written_at': entry.writtenAt.toUtc().toIso8601String(),
  };
}

Map<String, Object?> journalEntryChangeJson(JournalEntryChange change) {
  return {
    'project': change.project.name,
    'entry': journalEntryJson(change.entry),
  };
}

Map<String, Object?> linkJson(Link link) {
  return {'id': link.id, 'title': link.title, 'url': link.url};
}

Map<String, Object?> linkChangeJson(LinkChange change) {
  return {'project': change.project.name, 'link': linkJson(change.link)};
}

String? _dateText(DueDate? date) {
  if (date == null) {
    return null;
  }
  return date.toIso();
}
