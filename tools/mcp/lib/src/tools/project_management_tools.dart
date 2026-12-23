import 'package:dart_mcp/server.dart';
import 'package:kokonotsu_actions/kokonotsu_actions.dart';

import 'kokonotsu_tool.dart';
import 'project_tools.dart';

const newNameArgument = 'new_name';

/// Outils pour renommer, décrire et supprimer des projets.
List<KokonotsuTool> buildProjectManagementTools(ProjectActions actions) {
  Future<Object?> renameProject(ToolArguments arguments) async {
    final project = await actions.renameProject(
      arguments.readString(projectArgument),
      arguments.readString(newNameArgument),
    );
    return {'id': project.id, 'name': project.name};
  }

  Future<Object?> describeProject(ToolArguments arguments) async {
    final project = await actions.describeProject(
      arguments.readString(projectArgument),
      arguments.readOptionalString(descriptionArgument) ?? '',
    );
    return {
      'id': project.id,
      'name': project.name,
      'description': project.description,
    };
  }

  Future<Object?> deleteProject(ToolArguments arguments) async {
    final project = await actions.deleteProject(
      arguments.readString(projectArgument),
    );
    return {'id': project.id, 'name': project.name, 'deleted': true};
  }

  return [
    KokonotsuTool(
      definition: Tool(
        name: 'rename_project',
        description: 'Renomme un projet.',
        inputSchema: Schema.object(
          properties: {
            projectArgument: projectReferenceSchema(),
            newNameArgument: Schema.string(description: 'Nouveau nom.'),
          },
          required: [projectArgument, newNameArgument],
        ),
      ),
      action: renameProject,
    ),
    KokonotsuTool(
      definition: Tool(
        name: 'set_project_description',
        description:
            'Écrit ou remplace la description d\'un projet : ce qu\'il est, '
            'son but. Texte vide pour l\'effacer.',
        inputSchema: Schema.object(
          properties: {
            projectArgument: projectReferenceSchema(),
            descriptionArgument: projectDescriptionSchema(),
          },
          required: [projectArgument, descriptionArgument],
        ),
      ),
      action: describeProject,
    ),
    KokonotsuTool(
      definition: Tool(
        name: 'delete_project',
        description:
            'Supprime un projet et ses blocs (tâches, étapes, '
            'journal, liens). Les notes sont conservées. À utiliser seulement quand on le demande.',
        inputSchema: Schema.object(
          properties: {projectArgument: projectReferenceSchema()},
          required: [projectArgument],
        ),
      ),
      action: deleteProject,
    ),
  ];
}
