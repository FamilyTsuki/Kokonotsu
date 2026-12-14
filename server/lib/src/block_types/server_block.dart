import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:shelf_router/shelf_router.dart';

import '../progress/project_blocks.dart';

/// Ce qu'un type de bloc apporte au serveur : son type, pour vérifier ses
/// données, et ses routes, pour le lire et le modifier sans toucher au JSON
/// du bloc.
abstract class ServerBlock {
  const ServerBlock();

  BlockType get type;

  /// Ajoute au [router] les routes propres à ce bloc.
  void registerRoutes(Router router, ProjectBlocks projectBlocks);
}
