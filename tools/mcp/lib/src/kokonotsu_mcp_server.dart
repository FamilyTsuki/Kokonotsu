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

const _serverName = 'kokonotsu';
const _serverVersion = '0.1.0';
const _instructions =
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
           name: _serverName,
           version: _serverVersion,
         ),
         instructions: _instructions,
       ) {
    _registerAll(buildProjectTools(actions, blocks));
    _registerAll([buildProjectPlanTool(actions)]);
    _registerAll(buildProjectManagementTools(actions));
    _registerAll(buildNextTaskTools(actions));
    _registerAll(buildNoteTools(actions));
    _registerAll(buildNotificationTools(actions.apiClient));
    for (final block in blocks) {
      _registerAll(block.buildTools(actions));
    }
  }

  void _registerAll(List<KokonotsuTool> tools) {
    for (final tool in tools) {
      registerTool(tool.definition, tool.call);
    }
  }
}
