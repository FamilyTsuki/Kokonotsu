import 'package:dart_mcp/server.dart';
import 'package:kokonotsu_actions/kokonotsu_actions.dart';

import '../../tools/kokonotsu_tool.dart';
import '../../tools/project_tools.dart';
import 'task_json.dart';

const titleArgument = 'title';
const taskIdArgument = 'task_id';
const dueArgument = 'due';

/// Outils pour ajouter et cocher des tâches.
List<KokonotsuTool> buildTaskTools(ProjectActions actions) {
  Future<Object?> addTask(ToolArguments arguments) async {
    final change = await actions.addTask(
      arguments.readString(projectArgument),
      arguments.readString(titleArgument),
      due: arguments.readOptionalDueDate(dueArgument),
    );
    return taskChangeJson(change);
  }

  Future<Object?> setTaskDue(ToolArguments arguments) async {
    final change = await actions.setTaskDue(
      arguments.readString(projectArgument),
      arguments.readString(taskIdArgument),
      arguments.readOptionalDueDate(dueArgument),
    );
    return taskChangeJson(change);
  }

  ToolAction setTaskDone({required bool done}) {
    Future<Object?> run(ToolArguments arguments) async {
      final change = await actions.setTaskDone(
        arguments.readString(projectArgument),
        arguments.readString(taskIdArgument),
        done: done,
      );
      return taskChangeJson(change);
    }

    return run;
  }

  return [
    KokonotsuTool(
      definition: Tool(
        name: 'add_task',
        description:
            'Ajoute une tâche à faire à un projet. '
            'Crée la liste de tâches si le projet n\'en a pas.',
        inputSchema: Schema.object(
          properties: {
            projectArgument: projectReferenceSchema(),
            titleArgument: Schema.string(description: 'Titre de la tâche.'),
            dueArgument: _dueSchema(),
          },
          required: [projectArgument, titleArgument],
        ),
      ),
      action: addTask,
    ),
    KokonotsuTool(
      definition: _taskStateTool(
        name: 'complete_task',
        description: 'Marque une tâche comme faite.',
      ),
      action: setTaskDone(done: true),
    ),
    KokonotsuTool(
      definition: _taskStateTool(
        name: 'reopen_task',
        description: 'Remet une tâche à faire.',
      ),
      action: setTaskDone(done: false),
    ),
    KokonotsuTool(
      definition: Tool(
        name: 'set_task_due',
        description:
            'Donne une échéance à une tâche. Je reçois un rappel la veille '
            'et le jour même. Une date vide enlève l\'échéance.',
        inputSchema: Schema.object(
          properties: {
            projectArgument: projectReferenceSchema(),
            taskIdArgument: Schema.string(
              description: 'Id de la tâche, donné par get_project.',
            ),
            dueArgument: _dueSchema(),
          },
          required: [projectArgument, taskIdArgument, dueArgument],
        ),
      ),
      action: setTaskDue,
    ),
  ];
}

Schema _dueSchema() {
  return Schema.string(description: 'Échéance au format AAAA-MM-JJ.');
}

Tool _taskStateTool({required String name, required String description}) {
  return Tool(
    name: name,
    description: description,
    inputSchema: Schema.object(
      properties: {
        projectArgument: projectReferenceSchema(),
        taskIdArgument: Schema.string(
          description: 'Id de la tâche, donné par get_project.',
        ),
      },
      required: [projectArgument, taskIdArgument],
    ),
  );
}
