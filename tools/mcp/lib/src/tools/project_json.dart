import 'package:kokonotsu_actions/kokonotsu_actions.dart';

import '../blocks/journal/journal_entry_json.dart';
import '../blocks/links/link_json.dart';
import '../blocks/milestones/milestone_json.dart';
import '../blocks/tasks/task_json.dart';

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
