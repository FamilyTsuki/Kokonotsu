import 'package:kokonotsu_core/kokonotsu_core.dart';

import '../blocks/block_repository.dart';
import '../project_repository.dart';
import 'request_errors.dart';

/// Accès aux blocs d'un projet pour les routes qui lisent ou changent son
/// avancement.
class ProjectBlocks {
  ProjectBlocks({
    required this.projectRepository,
    required this.blockRepository,
    required this.generateId,
    required this.now,
  });

  final ProjectRepository projectRepository;
  final BlockRepository blockRepository;
  final String Function() generateId;
  final DateTime Function() now;

  /// Le projet [projectId], ou une [ResourceNotFoundException].
  Future<Project> requireProject(String projectId) async {
    final project = await projectRepository.findProject(projectId);
    if (project == null || project.isDeleted) {
      throw ResourceNotFoundException('Project "$projectId" does not exist.');
    }
    return project;
  }

  /// Blocs non supprimés du projet [projectId], qui doit exister.
  Future<List<Block>> listBlocks(String projectId) async {
    await requireProject(projectId);
    return blockRepository.listActiveBlocks(projectId);
  }

  /// Premier bloc de type [typeId] du projet, ou `null` s'il n'y en a pas.
  Future<Block?> findBlockOfType(String projectId, String typeId) async {
    for (final block in await listBlocks(projectId)) {
      if (block.type == typeId) {
        return block;
      }
    }
    return null;
  }

  /// Premier bloc de type [blockType] du projet, créé s'il n'existe pas.
  Future<Block> findOrAddBlock(String projectId, BlockType blockType) async {
    final existingBlock = await findBlockOfType(projectId, blockType.id);
    if (existingBlock != null) {
      return existingBlock;
    }
    final blocks = await blockRepository.listActiveBlocks(projectId);
    final newBlock = Block(
      id: generateId(),
      projectId: projectId,
      type: blockType.id,
      position: blocks.length,
      schemaVersion: blockType.schemaVersion,
      data: blockType.createInitialData(),
      updatedAt: now(),
    );
    await blockRepository.saveBlock(newBlock);
    return newBlock;
  }

  /// Enregistre [newData] dans [block], daté de maintenant.
  Future<void> saveData(Block block, Map<String, Object?> newData) async {
    await blockRepository.saveBlock(block.withData(newData, now()));
  }
}
