import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'blocks/journal/journal_mcp_block.dart';
import 'blocks/links/links_mcp_block.dart';
import 'blocks/milestones/milestones_mcp_block.dart';
import 'blocks/tasks/tasks_mcp_block.dart';
import 'mcp_block.dart';

/// Blocs connus du serveur MCP, dans l'ordre où `get_project` les donne. Un
/// nouveau type de bloc s'ajoute ici.
const mcpBlocks = <McpBlock>[
  TasksMcpBlock(),
  MilestonesMcpBlock(),
  LinksMcpBlock(),
  JournalMcpBlock(),
];

/// Registre qui connaît le type de chacun des [blocks].
BlockRegistry buildMcpBlockRegistry(List<McpBlock> blocks) {
  final registry = BlockRegistry();
  for (final block in blocks) {
    registry.register(block.type);
  }
  return registry;
}
