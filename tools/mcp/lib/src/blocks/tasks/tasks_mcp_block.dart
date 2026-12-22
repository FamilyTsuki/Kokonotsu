import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

import '../../mcp_block.dart';
import '../../tools/kokonotsu_tool.dart';
import 'task_edit_tools.dart';
import 'task_json.dart';
import 'task_tools.dart';

/// Bloc tâches dans le serveur MCP.
class TasksMcpBlock extends McpBlock {
  const TasksMcpBlock();

  @override
  BlockType get type {
    return const TasksBlockType();
  }

  @override
  String get detailsKey {
    return 'tasks';
  }

  @override
  Object? detailsJson(List<Block> blocks) {
    final items = <Map<String, Object?>>[];
    for (final item in readTasks(blocks)) {
      items.add(taskJson(item));
    }
    return items;
  }

  @override
  List<KokonotsuTool> buildTools(ProjectActions actions) {
    return [...buildTaskTools(actions), ...buildTaskEditTools(actions)];
  }
}
