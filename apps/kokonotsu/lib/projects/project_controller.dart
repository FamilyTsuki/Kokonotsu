import 'package:kokonotsu_client/kokonotsu_client.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';

import '../api/api_controller.dart';
import '../auth/session.dart';

/// Blocs d'un projet, affichés sur l'écran du projet.
class ProjectController extends ApiController {
  ProjectController({
    required this.apiClient,
    required this.project,
    required Session session,
  }) : super(session);

  final ApiClient apiClient;
  final Project project;

  List<Block> blocks = [];

  Future<void> load() async {
    await runApiCall(_loadBlocks);
  }

  Future<void> addBlock(String type) async {
    Future<void> addThenLoad() async {
      await apiClient.addBlock(project.id, type);
      await _loadBlocks();
    }

    await runApiCall(addThenLoad);
  }

  Future<void> removeBlock(Block block) async {
    Future<void> removeThenLoad() async {
      await apiClient.deleteBlock(block.id);
      await _loadBlocks();
    }

    await runApiCall(removeThenLoad);
  }

  Future<void> updateBlockData(Block block, Map<String, Object?> data) async {
    Future<void> update() async {
      final updatedBlock = await apiClient.updateBlockData(block.id, data);
      _replaceBlock(updatedBlock);
    }

    await runApiCall(update);
  }

  Future<void> _loadBlocks() async {
    blocks = await apiClient.listBlocks(project.id);
  }

  void _replaceBlock(Block updatedBlock) {
    final updatedBlocks = <Block>[];
    for (final block in blocks) {
      if (block.id == updatedBlock.id) {
        updatedBlocks.add(updatedBlock);
      } else {
        updatedBlocks.add(block);
      }
    }
    blocks = updatedBlocks;
  }
}
