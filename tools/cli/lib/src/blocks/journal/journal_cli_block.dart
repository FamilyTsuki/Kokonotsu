import 'package:args/command_runner.dart';
import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_journal_block/kokonotsu_journal_block.dart';

import '../../cli_block.dart';
import '../../koko_context.dart';
import 'journal_command.dart';
import 'journal_output.dart';

/// Bloc journal dans `koko`.
class JournalCliBlock extends CliBlock {
  const JournalCliBlock();

  @override
  BlockType get type {
    return const JournalBlockType();
  }

  @override
  List<Command<void>> buildCommands(KokoContext context) {
    return [JournalCommand(context)];
  }

  @override
  void writeDetails(StringSink output, List<Block> blocks) {
    writeJournal(output, readJournal(blocks));
  }
}
