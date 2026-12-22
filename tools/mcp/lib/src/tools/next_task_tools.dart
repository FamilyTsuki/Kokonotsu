import 'package:dart_mcp/server.dart';
import 'package:kokonotsu_actions/kokonotsu_actions.dart';

import 'kokonotsu_tool.dart';
import 'open_task_json.dart';

const limitArgument = 'limit';

/// Outil qui donne les prochaines tâches à faire, tous projets confondus.
List<KokonotsuTool> buildNextTaskTools(ProjectActions actions) {
  Future<Object?> getNextTasks(ToolArguments arguments) async {
    final openTasks = await actions.nextTasks(
      limit: arguments.readOptionalPositiveInt(limitArgument),
    );
    final views = <Map<String, Object?>>[];
    for (final openTask in openTasks) {
      views.add(openTaskJson(openTask));
    }
    return views;
  }

  return [
    KokonotsuTool(
      definition: Tool(
        name: 'get_next_tasks',
        description:
            'Donne les tâches pas encore faites de tous les projets, les plus '
            'urgentes d\'abord : échéance la plus proche, puis les tâches sans '
            'échéance.',
        inputSchema: Schema.object(
          properties: {
            limitArgument: Schema.int(
              description: 'Nombre maximum de tâches, toutes si absent.',
            ),
          },
        ),
      ),
      action: getNextTasks,
    ),
  ];
}
