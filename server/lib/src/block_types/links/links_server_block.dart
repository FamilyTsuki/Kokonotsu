import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_links_block/kokonotsu_links_block.dart';
import 'package:shelf_router/shelf_router.dart';

import '../../progress/project_blocks.dart';
import '../server_block.dart';
import 'link_routes.dart';

/// Bloc liens côté serveur.
class LinksServerBlock extends ServerBlock {
  const LinksServerBlock();

  @override
  BlockType get type {
    return const LinksBlockType();
  }

  @override
  void registerRoutes(Router router, ProjectBlocks projectBlocks) {
    LinkRoutes(projectBlocks).register(router);
  }
}
