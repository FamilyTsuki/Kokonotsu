import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'tools/kokonotsu_tool.dart';

/// Ce qu'un type de bloc apporte au serveur MCP : son type, ses outils et ce
/// que `get_project` donne de lui.
abstract class McpBlock {
  const McpBlock();

  BlockType get type;

  /// Clé de ce bloc dans la réponse de `get_project`, comme `tasks`.
  String get detailsKey;

  /// Contenu de ce bloc pris parmi [blocks], en JSON.
  Object? detailsJson(List<Block> blocks);

  /// Outils propres à ce bloc, comme `add_task`.
  List<KokonotsuTool> buildTools(ProjectActions actions);
}
