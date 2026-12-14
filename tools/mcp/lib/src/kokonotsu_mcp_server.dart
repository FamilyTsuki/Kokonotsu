import 'package:dart_mcp/server.dart';
import 'package:kokonotsu_actions/kokonotsu_actions.dart';

import 'blocks/journal/journal_tools.dart';
import 'blocks/links/link_tools.dart';
import 'blocks/milestones/milestone_tools.dart';
import 'blocks/tasks/task_edit_tools.dart';
import 'blocks/tasks/task_tools.dart';
import 'tools/kokonotsu_tool.dart';
import 'tools/next_task_tools.dart';
import 'tools/notification_tools.dart';
import 'tools/project_management_tools.dart';
import 'tools/project_tools.dart';

const _serverName = 'kokonotsu';
const _serverVersion = '0.1.0';
const _instructions =
    'Kokonotsu suit l\'avancement de projets. '
    'Mettre à jour les tâches du projet sur lequel tu travailles '
    'quand tu en termines une ou quand tu en découvres une nouvelle, '
    'valider ses étapes quand elles sont atteintes, '
    'noter dans son journal ce qui a été fait ou décidé, '
    'et garder dans ses liens les adresses utiles (dépôt, doc...).';

/// Serveur MCP qui donne à une IA l'accès aux projets Kokonotsu.
base class KokonotsuMcpServer extends MCPServer with ToolsSupport {
  KokonotsuMcpServer(super.channel, {required ProjectActions actions})
    : super.fromStreamChannel(
        implementation: Implementation(
          name: _serverName,
          version: _serverVersion,
        ),
        instructions: _instructions,
      ) {
    _registerAll(buildProjectTools(actions));
    _registerAll(buildProjectManagementTools(actions));
    _registerAll(buildTaskTools(actions));
    _registerAll(buildTaskEditTools(actions));
    _registerAll(buildNextTaskTools(actions));
    _registerAll(buildMilestoneTools(actions));
    _registerAll(buildJournalTools(actions));
    _registerAll(buildLinkTools(actions));
    _registerAll(buildNotificationTools(actions.apiClient));
  }

  void _registerAll(List<KokonotsuTool> tools) {
    for (final tool in tools) {
      registerTool(tool.definition, tool.call);
    }
  }
}
