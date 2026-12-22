import 'package:kokonotsu_milestones_block/kokonotsu_milestones_block.dart';

import '../../progress/date_json.dart';

Map<String, Object?> milestoneJson(Milestone milestone) {
  return {
    'id': milestone.id,
    'title': milestone.title,
    'reached': milestone.reached,
    'target': dateText(milestone.target),
  };
}
