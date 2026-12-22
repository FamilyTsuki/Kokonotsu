import 'package:dart_mcp/server.dart';
import 'package:kokonotsu_actions/kokonotsu_actions.dart';

import '../../tools/kokonotsu_tool.dart';
import '../../tools/project_tools.dart';
import 'milestone_json.dart';

const milestoneTitleArgument = 'title';
const milestoneIdArgument = 'milestone_id';
const targetArgument = 'target';

/// Outils pour ajouter, valider et dater les étapes d'un projet.
List<KokonotsuTool> buildMilestoneTools(ProjectActions actions) {
  Future<Object?> addMilestone(ToolArguments arguments) async {
    final change = await actions.addMilestone(
      arguments.readString(projectArgument),
      arguments.readString(milestoneTitleArgument),
      target: arguments.readOptionalDueDate(targetArgument),
    );
    return milestoneChangeJson(change);
  }

  Future<Object?> setMilestoneTarget(ToolArguments arguments) async {
    final change = await actions.setMilestoneTarget(
      arguments.readString(projectArgument),
      arguments.readString(milestoneIdArgument),
      arguments.readOptionalDueDate(targetArgument),
    );
    return milestoneChangeJson(change);
  }

  ToolAction setMilestoneReached({required bool reached}) {
    Future<Object?> run(ToolArguments arguments) async {
      final change = await actions.setMilestoneReached(
        arguments.readString(projectArgument),
        arguments.readString(milestoneIdArgument),
        reached: reached,
      );
      return milestoneChangeJson(change);
    }

    return run;
  }

  return [
    KokonotsuTool(
      definition: Tool(
        name: 'add_milestone',
        description:
            'Ajoute une grande étape à un projet, avec une date cible si '
            'besoin. Crée la liste d\'étapes si le projet n\'en a pas.',
        inputSchema: Schema.object(
          properties: {
            projectArgument: projectReferenceSchema(),
            milestoneTitleArgument: Schema.string(
              description: 'Titre de l\'étape.',
            ),
            targetArgument: _targetSchema(),
          },
          required: [projectArgument, milestoneTitleArgument],
        ),
      ),
      action: addMilestone,
    ),
    KokonotsuTool(
      definition: _milestoneStateTool(
        name: 'reach_milestone',
        description: 'Marque une étape comme atteinte.',
      ),
      action: setMilestoneReached(reached: true),
    ),
    KokonotsuTool(
      definition: _milestoneStateTool(
        name: 'reopen_milestone',
        description: 'Remet une étape à atteindre.',
      ),
      action: setMilestoneReached(reached: false),
    ),
    KokonotsuTool(
      definition: Tool(
        name: 'set_milestone_target',
        description:
            'Change la date cible d\'une étape. Une date vide l\'enlève.',
        inputSchema: Schema.object(
          properties: {
            projectArgument: projectReferenceSchema(),
            milestoneIdArgument: _milestoneIdSchema(),
            targetArgument: _targetSchema(),
          },
          required: [projectArgument, milestoneIdArgument, targetArgument],
        ),
      ),
      action: setMilestoneTarget,
    ),
  ];
}

Schema _targetSchema() {
  return Schema.string(description: 'Date cible au format AAAA-MM-JJ.');
}

Schema _milestoneIdSchema() {
  return Schema.string(description: 'Id de l\'étape, donné par get_project.');
}

Tool _milestoneStateTool({required String name, required String description}) {
  return Tool(
    name: name,
    description: description,
    inputSchema: Schema.object(
      properties: {
        projectArgument: projectReferenceSchema(),
        milestoneIdArgument: _milestoneIdSchema(),
      },
      required: [projectArgument, milestoneIdArgument],
    ),
  );
}
