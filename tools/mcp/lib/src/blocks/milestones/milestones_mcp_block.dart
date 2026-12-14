import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_milestones_block/kokonotsu_milestones_block.dart';

import '../../mcp_block.dart';
import '../../tools/kokonotsu_tool.dart';
import 'milestone_json.dart';
import 'milestone_tools.dart';

/// Bloc étapes dans le serveur MCP.
class MilestonesMcpBlock extends McpBlock {
  const MilestonesMcpBlock();

  @override
  BlockType get type {
    return const MilestonesBlockType();
  }

  @override
  String get detailsKey {
    return 'milestones';
  }

  @override
  Object? detailsJson(List<Block> blocks) {
    final items = <Map<String, Object?>>[];
    for (final item in readMilestones(blocks)) {
      items.add(milestoneJson(item));
    }
    return items;
  }

  @override
  List<KokonotsuTool> buildTools(ProjectActions actions) {
    return buildMilestoneTools(actions);
  }
}
