import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';
import 'package:material_ui/material_ui.dart';

import 'tasks/tasks_block_view.dart';

/// Contenu propre au type du bloc, ou `null` si l'app ne sait pas l'afficher.
Widget? buildBlockBody(
  Block block,
  Future<void> Function(Map<String, Object?> data) onDataChanged,
) {
  if (block.type == const TasksBlockType().id) {
    return TasksBlockView(block: block, onDataChanged: onDataChanged);
  }
  return null;
}
