import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:material_ui/material_ui.dart';

/// Enregistre les nouvelles données d'un bloc.
typedef BlockDataSaver = Future<void> Function(Map<String, Object?> data);

/// Ce qu'un type de bloc apporte à l'app : son type, pour lire ses données,
/// et sa vue, affichée dans le cadre commun des blocs.
abstract class AppBlock {
  const AppBlock();

  BlockType get type;

  /// Contenu du [block], qui passe ses changements à [onDataChanged].
  Widget buildView(Block block, BlockDataSaver onDataChanged);
}
