import 'package:dart_mcp/server.dart';
import 'package:kokonotsu_actions/kokonotsu_actions.dart';

import '../mcp_block.dart';
import 'kokonotsu_tool.dart';
import 'project_json.dart';

const projectArgument = 'project';
const nameArgument = 'name';

/// Outils pour lire et créer des projets. `get_project` donne le contenu de
/// chacun des [blocks].
List<KokonotsuTool> buildProjectTools(
  ProjectActions actions,
  List<McpBlock> blocks,
) {
  Future<Object?> listProjects(ToolArguments arguments) async {
    final views = <Map<String, Object?>>[];
    for (final summary in await actions.listProjects()) {
      views.add(projectSummaryJson(summary));
    }
    return views;
  }

  Future<Object?> getProject(ToolArguments arguments) async {
    final details = await actions.getProject(
      arguments.readString(projectArgument),
    );
    return projectDetailsJson(details, blocks);
  }

  Future<Object?> createProject(ToolArguments arguments) async {
    final project = await actions.createProject(
      arguments.readString(nameArgument),
    );
    return {'id': project.id, 'name': project.name};
  }

  return [
    KokonotsuTool(
      definition: Tool(
        name: 'list_projects',
        description: 'Liste les projets avec leur avancement en pourcentage.',
        inputSchema: Schema.object(),
      ),
      action: listProjects,
    ),
    KokonotsuTool(
      definition: Tool(
        name: 'get_project',
        description:
            'Donne l\'avancement, les tâches, les étapes, les liens et le '
            'journal d\'un projet. Le journal va de la note la plus récente à la '
            'plus ancienne.',
        inputSchema: Schema.object(
          properties: {projectArgument: projectReferenceSchema()},
          required: [projectArgument],
        ),
      ),
      action: getProject,
    ),
    KokonotsuTool(
      definition: Tool(
        name: 'create_project',
        description: 'Crée un projet vide.',
        inputSchema: Schema.object(
          properties: {
            nameArgument: Schema.string(description: 'Nom du projet.'),
          },
          required: [nameArgument],
        ),
      ),
      action: createProject,
    ),
  ];
}

/// Schéma de l'argument qui désigne un projet.
Schema projectReferenceSchema() {
  return Schema.string(
    description: 'Id du projet, ou son nom (sans tenir compte des majuscules).',
  );
}
