import 'package:kokonotsu_actions/kokonotsu_actions.dart';

import '../mcp_block.dart';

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
    'description': summary.project.description,
    'progress_percent': progressPercent(summary.progress),
  };
}

/// Le projet, son avancement, puis le contenu de chacun des [blocks].
Map<String, Object?> projectDetailsJson(
  ProjectDetails details,
  List<McpBlock> blocks,
) {
  final json = <String, Object?>{
    'id': details.project.id,
    'name': details.project.name,
    'description': details.project.description,
    'progress_percent': progressPercent(details.progress),
  };
  for (final block in blocks) {
    json[block.detailsKey] = block.detailsJson(details.blocks);
  }
  return json;
}
