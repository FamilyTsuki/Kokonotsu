import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_milestones_block/kokonotsu_milestones_block.dart';

import '../../tools/date_json.dart';

Map<String, Object?> milestoneJson(Milestone milestone) {
  return {
    'id': milestone.id,
    'title': milestone.title,
    'reached': milestone.reached,
    'target': dateText(milestone.target),
  };
}

Map<String, Object?> milestoneChangeJson(MilestoneChange change) {
  return {
    'project': change.project.name,
    'milestone': milestoneJson(change.milestone),
  };
}
