import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_sync/kokonotsu_sync.dart';

import '../blocks/block_repository.dart';
import '../note_repository.dart';
import '../project_repository.dart';

/// Vérifie puis enregistre les changements envoyés par un appareil.
class IncomingChanges {
  IncomingChanges({
    required this.projectRepository,
    required this.blockRepository,
    required this.registry,
    required this.noteRepository,
  });

  final ProjectRepository projectRepository;
  final BlockRepository blockRepository;
  final NoteRepository noteRepository;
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
    for (final note in request.notes) {
      final id = note.projectId.value;
      if (id != null && !await _projectExists(id, request.projects)) {
        return 'Project "$id" of note "${note.id}" does not exist.';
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
    for (final note in request.notes) {
      await _applyNote(note);
    }
  }

  Future<void> _applyNote(Note incoming) async {
    final stored = await noteRepository.findNote(incoming.id);
    var note = incoming;
    if (stored != null) {
      final merge = mergeNote(stored, incoming);
      if (!merge.changed) {
        return;
      }
      note = merge.value;
    }
    final projectId = note.projectId.value;
    if (projectId != null) {
      final project = await projectRepository.findProject(projectId);
      final deletedAt = project?.deletedAt;
      if (deletedAt != null) {
        note = note.detachFromProject(deletedAt);
      }
    }
    await noteRepository.saveNote(note);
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
