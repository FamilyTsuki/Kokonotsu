import 'package:dart_mcp/server.dart';
import 'package:kokonotsu_actions/kokonotsu_actions.dart';

import '../../tools/kokonotsu_tool.dart';
import '../../tools/project_tools.dart';
import 'link_json.dart';

const linkTitleArgument = 'title';
const linkUrlArgument = 'url';
const linkIdArgument = 'link_id';

/// Outils pour ajouter et supprimer les liens d'un projet.
List<KokonotsuTool> buildLinkTools(ProjectActions actions) {
  Future<Object?> addLink(ToolArguments arguments) async {
    final change = await actions.addLink(
      arguments.readString(projectArgument),
      arguments.readString(linkTitleArgument),
      arguments.readString(linkUrlArgument),
    );
    return linkChangeJson(change);
  }

  Future<Object?> removeLink(ToolArguments arguments) async {
    final change = await actions.removeLink(
      arguments.readString(projectArgument),
      arguments.readString(linkIdArgument),
    );
    return linkChangeJson(change);
  }

  return [
    KokonotsuTool(
      definition: Tool(
        name: 'add_link',
        description:
            'Ajoute un lien utile à un projet : dépôt, documentation, '
            'maquettes, ticket... Crée le bloc liens si le projet n\'en a pas.',
        inputSchema: Schema.object(
          properties: {
            projectArgument: projectReferenceSchema(),
            linkTitleArgument: Schema.string(
              description: 'Titre court du lien.',
            ),
            linkUrlArgument: Schema.string(
              description: 'Adresse du lien. https:// est ajouté s\'il manque.',
            ),
          },
          required: [projectArgument, linkTitleArgument, linkUrlArgument],
        ),
      ),
      action: addLink,
    ),
    KokonotsuTool(
      definition: Tool(
        name: 'remove_link',
        description: 'Supprime un lien d\'un projet.',
        inputSchema: Schema.object(
          properties: {
            projectArgument: projectReferenceSchema(),
            linkIdArgument: Schema.string(
              description: 'Id du lien, donné par get_project.',
            ),
          },
          required: [projectArgument, linkIdArgument],
        ),
      ),
      action: removeLink,
    ),
  ];
}
