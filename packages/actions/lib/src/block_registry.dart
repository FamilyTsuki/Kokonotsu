import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_journal_block/kokonotsu_journal_block.dart';
import 'package:kokonotsu_links_block/kokonotsu_links_block.dart';
import 'package:kokonotsu_milestones_block/kokonotsu_milestones_block.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

/// Types de blocs connus de la CLI et du serveur MCP.
BlockRegistry buildBlockRegistry() {
  final registry = BlockRegistry();
  registry.register(const TasksBlockType());
  registry.register(const MilestonesBlockType());
  registry.register(const JournalBlockType());
  registry.register(const LinksBlockType());
  return registry;
}
