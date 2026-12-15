import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

/// Types de blocs connus de la CLI et du serveur MCP.
BlockRegistry buildBlockRegistry() {
  final registry = BlockRegistry();
  registry.register(const TasksBlockType());
  return registry;
}
