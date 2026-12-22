import 'package:dart_mcp/server.dart';
import 'package:kokonotsu_actions/kokonotsu_actions.dart';

import '../../tools/kokonotsu_tool.dart';
import '../../tools/project_tools.dart';
import 'task_json.dart';
import 'task_tools.dart';

/// Outils pour renommer et supprimer des tâches.
List<KokonotsuTool> buildTaskEditTools(ProjectActions actions) {
  Future<Object?> renameTask(ToolArguments arguments) async {
    final change = await actions.renameTask(
      arguments.readString(projectArgument),
      arguments.readString(taskIdArgument),
      arguments.readString(titleArgument),
    );
    return taskChangeJson(change);
  }

  Future<Object?> removeTask(ToolArguments arguments) async {
    final change = await actions.removeTask(
      arguments.readString(projectArgument),
      arguments.readString(taskIdArgument),
    );
    return taskChangeJson(change);
  }

  return [
    KokonotsuTool(
      definition: Tool(
        name: 'rename_task',
        description: 'Change le titre d\'une tâche.',
        inputSchema: Schema.object(
          properties: {
            projectArgument: projectReferenceSchema(),
            taskIdArgument: _taskIdSchema(),
            titleArgument: Schema.string(description: 'Nouveau titre.'),
          },
          required: [projectArgument, taskIdArgument, titleArgument],
        ),
      ),
      action: renameTask,
    ),
    KokonotsuTool(
      definition: Tool(
        name: 'remove_task',
        description:
            'Supprime une tâche devenue inutile. Pour une tâche terminée, '
            'utiliser plutôt complete_task.',
        inputSchema: Schema.object(
          properties: {
            projectArgument: projectReferenceSchema(),
            taskIdArgument: _taskIdSchema(),
          },
          required: [projectArgument, taskIdArgument],
        ),
      ),
      action: removeTask,
    ),
  ];
}

Schema _taskIdSchema() {
  return Schema.string(description: 'Id de la tâche, donné par get_project.');
}
