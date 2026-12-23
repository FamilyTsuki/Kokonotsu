import 'package:dart_mcp/server.dart';
import 'package:kokonotsu_actions/kokonotsu_actions.dart';

import 'mcp_block.dart';
import 'mcp_blocks.dart';
import 'tools/kokonotsu_tool.dart';
import 'tools/next_task_tools.dart';
import 'tools/note_tools.dart';
import 'tools/notification_tools.dart';
import 'tools/project_management_tools.dart';
import 'tools/project_plan_tool.dart';
import 'tools/project_tools.dart';

const mcpServerName = 'kokonotsu';
const mcpServerVersion = '0.1.0';
const mcpInstructions =
    'Kokonotsu suit l\'avancement de projets. '
    'Pour un nouveau plan, clarifier les objectifs puis présenter un aperçu '
    'avec create_project_plan. Attendre la validation explicite du plan avant '
    'de renvoyer les mêmes arguments avec confirmed=true. Vérifier ensuite '
    'avec get_project et list_notes en utilisant l’identifiant obtenu. '
    'Mettre à jour les tâches du projet sur lequel tu travailles '
    'quand tu en termines une ou quand tu en découvres une nouvelle, '
    'valider ses étapes quand elles sont atteintes, '
    'noter dans son journal ce qui a été fait ou décidé, '
    'et garder dans ses liens les adresses utiles (dépôt, doc...).';

/// Serveur MCP qui donne à une IA l'accès aux projets Kokonotsu. Chacun des
/// blocs ajoute ses outils.
base class KokonotsuMcpServer extends MCPServer with ToolsSupport {
  KokonotsuMcpServer(
    super.channel, {
    required ProjectActions actions,
    List<McpBlock> blocks = mcpBlocks,
  }) : super.fromStreamChannel(
         implementation: Implementation(
           name: mcpServerName,
           version: mcpServerVersion,
         ),
         instructions: mcpInstructions,
       ) {
    for (final tool in buildMcpTools(actions, blocks)) {
      registerTool(tool.definition, tool.call);
    }
  }
}

List<KokonotsuTool> buildMcpTools(
  ProjectActions actions,
  List<McpBlock> blocks,
) {
  return [
    ...buildProjectTools(actions, blocks),
    buildProjectPlanTool(actions),
    ...buildProjectManagementTools(actions),
    ...buildNextTaskTools(actions),
    ...buildNoteTools(actions),
    ...buildNotificationTools(actions.apiClient),
    for (final block in blocks) ...block.buildTools(actions),
  ];
}
