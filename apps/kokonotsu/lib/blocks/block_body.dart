import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_journal_block/kokonotsu_journal_block.dart';
import 'package:kokonotsu_links_block/kokonotsu_links_block.dart';
import 'package:kokonotsu_milestones_block/kokonotsu_milestones_block.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';
import 'package:material_ui/material_ui.dart';

import 'journal/journal_block_view.dart';
import 'links/links_block_view.dart';
import 'milestones/milestones_block_view.dart';
import 'tasks/tasks_block_view.dart';

/// Contenu propre au type du bloc, ou `null` si l'app ne sait pas l'afficher.
Widget? buildBlockBody(
  Block block,
  Future<void> Function(Map<String, Object?> data) onDataChanged,
) {
  if (block.type == const TasksBlockType().id) {
    return TasksBlockView(block: block, onDataChanged: onDataChanged);
  }
  if (block.type == const MilestonesBlockType().id) {
    return MilestonesBlockView(block: block, onDataChanged: onDataChanged);
  }
  if (block.type == const JournalBlockType().id) {
    return JournalBlockView(block: block, onDataChanged: onDataChanged);
  }
  if (block.type == const LinksBlockType().id) {
    return LinksBlockView(block: block, onDataChanged: onDataChanged);
  }
  return null;
}
