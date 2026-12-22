import 'package:args/command_runner.dart';
import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_links_block/kokonotsu_links_block.dart';

import '../../cli_block.dart';
import '../../koko_context.dart';
import 'link_command.dart';
import 'links_output.dart';

/// Bloc liens dans `koko`.
class LinksCliBlock extends CliBlock {
  const LinksCliBlock();

  @override
  BlockType get type {
    return const LinksBlockType();
  }

  @override
  List<Command<void>> buildCommands(KokoContext context) {
    return [LinkCommand(context)];
  }

  @override
  void writeDetails(StringSink output, List<Block> blocks) {
    writeLinks(output, readLinks(blocks));
  }
}
