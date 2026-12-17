import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_sync/kokonotsu_sync.dart';

import '../blocks/block_repository.dart';
import '../project_repository.dart';

/// Vérifie puis enregistre les changements envoyés par un appareil.
class IncomingChanges {
  IncomingChanges({
    required this.projectRepository,
    required this.blockRepository,
    required this.registry,
  });

  final ProjectRepository projectRepository;
  final BlockRepository blockRepository;
  final BlockRegistry registry;

  /// Message d'erreur si un changement est invalide, sinon `null`.
  Future<String?> findError(SyncRequest request) async {
    for (final project in request.projects) {
      if (project.name.trim().isEmpty) {
        return 'Project "${project.id}" must have a name.';
      }
    }
    for (final block in request.blocks) {
      final blockError = await _findBlockError(block, request.projects);
      if (blockError != null) {
        return blockError;
      }
    }
    return null;
  }

  /// Fusionne chaque changement avec la version stockée.
  Future<void> apply(SyncRequest request) async {
    for (final project in request.projects) {
      await _applyProject(project);
    }
    for (final block in request.blocks) {
      await _applyBlock(block);
    }
  }

  Future<String?> _findBlockError(
    Block block,
    List<Project> incomingProjects,
  ) async {
    final blockType = registry.find(block.type);
    if (blockType == null) {
      return 'Block type "${block.type}" does not exist.';
    }
    final dataError = blockType.findDataError(block.data);
    if (dataError != null) {
      return 'Block "${block.id}": $dataError';
    }
    final projectExists = await _projectExists(
      block.projectId,
      incomingProjects,
    );
    if (!projectExists) {
      return 'Project "${block.projectId}" of block "${block.id}" does not exist.';
    }
    return null;
  }

  Future<bool> _projectExists(
    String projectId,
    List<Project> incomingProjects,
  ) async {
    for (final project in incomingProjects) {
      if (project.id == projectId) {
        return true;
      }
    }
    final storedProject = await projectRepository.findProject(projectId);
    return storedProject != null;
  }

  Future<void> _applyProject(Project incoming) async {
    final stored = await projectRepository.findProject(incoming.id);
    if (stored == null) {
      await projectRepository.saveProject(incoming);
      return;
    }
    final merge = mergeProject(stored, incoming);
    if (merge.changed) {
      await projectRepository.saveProject(merge.value);
    }
  }

  Future<void> _applyBlock(Block incoming) async {
    final stored = await blockRepository.findBlock(incoming.id);
    if (stored == null) {
      await blockRepository.saveBlock(incoming);
      return;
    }
    final merge = mergeBlock(stored, incoming);
    if (merge.changed) {
      await blockRepository.saveBlock(merge.value);
    }
  }
}
