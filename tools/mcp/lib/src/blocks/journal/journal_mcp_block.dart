import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_journal_block/kokonotsu_journal_block.dart';

import '../../mcp_block.dart';
import '../../tools/kokonotsu_tool.dart';
import 'journal_entry_json.dart';
import 'journal_tools.dart';

/// Bloc journal dans le serveur MCP.
class JournalMcpBlock extends McpBlock {
  const JournalMcpBlock();

  @override
  BlockType get type {
    return const JournalBlockType();
  }

  @override
  String get detailsKey {
    return 'journal';
  }

  @override
  Object? detailsJson(List<Block> blocks) {
    final items = <Map<String, Object?>>[];
    for (final item in readJournal(blocks)) {
      items.add(journalEntryJson(item));
    }
    return items;
  }

  @override
  List<KokonotsuTool> buildTools(ProjectActions actions) {
    return buildJournalTools(actions);
  }
}
