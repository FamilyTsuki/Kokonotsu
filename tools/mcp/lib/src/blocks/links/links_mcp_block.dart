import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_links_block/kokonotsu_links_block.dart';

import '../../mcp_block.dart';
import '../../tools/kokonotsu_tool.dart';
import 'link_json.dart';
import 'link_tools.dart';

/// Bloc liens dans le serveur MCP.
class LinksMcpBlock extends McpBlock {
  const LinksMcpBlock();

  @override
  BlockType get type {
    return const LinksBlockType();
  }

  @override
  String get detailsKey {
    return 'links';
  }

  @override
  Object? detailsJson(List<Block> blocks) {
    final items = <Map<String, Object?>>[];
    for (final item in readLinks(blocks)) {
      items.add(linkJson(item));
    }
    return items;
  }

  @override
  List<KokonotsuTool> buildTools(ProjectActions actions) {
    return buildLinkTools(actions);
  }
}
