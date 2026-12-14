import 'package:args/command_runner.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'koko_context.dart';

/// Ce qu'un type de bloc apporte à `koko` : son type, ses commandes et ce
/// que `koko show` affiche de lui.
abstract class CliBlock {
  const CliBlock();

  BlockType get type;

  /// Commandes propres à ce bloc, comme `koko task`.
  List<Command<void>> buildCommands(KokoContext context);

  /// Écrit dans [output] le contenu de ce bloc pris parmi [blocks].
  void writeDetails(StringSink output, List<Block> blocks);
}
