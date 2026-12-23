import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'local_store.dart';

/// Changements faits sur l'appareil : enregistrés tout de suite dans la copie
/// locale, et marqués en attente d'envoi au serveur.
class LocalChanges {
  LocalChanges({
    required this.store,
    required this.registry,
    required this.generateId,
    required this.now,
  });

  final LocalStore store;
  final BlockRegistry registry;
  final String Function() generateId;
  final DateTime Function() now;

  Future<Note> createNote(
    String text, {
    String? projectId,
    NoteKind kind = NoteKind.note,
  }) async {
    final note = Note.create(
      text: text,
      projectId: projectId,
      kind: kind,
      now: now(),
    );
    await store.saveNote(note, pending: true);
    return note;
  }

  Future<Project> createProject(String name) async {
    final createdAt = now();
    final project = Project(
      id: generateId(),
      name: name.trim(),
      createdAt: createdAt,
      updatedAt: createdAt,
    );
    await store.saveProject(project, pending: true);
    return project;
  }

  /// Donne au projet le nom [newName], sans espaces autour.
  Future<Project> renameProject(Project project, String newName) async {
    final renamedProject = project.withName(newName.trim(), now());
    await store.saveProject(renamedProject, pending: true);
    return renamedProject;
  }

  /// Donne au projet la description [newDescription], sans espaces autour.
  Future<Project> describeProject(
    Project project,
    String newDescription,
  ) async {
    final describedProject = project.withDescription(newDescription, now());
    await store.saveProject(describedProject, pending: true);
    return describedProject;
  }

  /// Supprime le projet. Il reste dans la copie locale, marqué supprimé,
  /// jusqu'à ce que le serveur l'ait reçu.
  Future<void> deleteProject(Project project) async {
    await store.saveProject(project.delete(now()), pending: true);
  }

  /// Ajoute à la fin du projet un bloc du type [typeId], avec ses données de départ.
  Future<Block> addBlock(String projectId, String typeId) async {
    final blockType = registry.find(typeId);
    if (blockType == null) {
      throw ArgumentError.value(typeId, 'typeId', 'Unknown block type');
    }
    final existingBlocks = await store.listBlocks(projectId);
    final block = Block(
      id: generateId(),
      projectId: projectId,
      type: blockType.id,
      position: existingBlocks.length,
      schemaVersion: blockType.schemaVersion,
      data: blockType.createInitialData(),
      updatedAt: now(),
    );
    await store.saveBlock(block, pending: true);
    return block;
  }

  /// Premier bloc du type [typeId] dans le projet, ajouté s'il n'y en a pas.
  Future<Block> findOrAddBlock(String projectId, String typeId) async {
    for (final block in await store.listBlocks(projectId)) {
      if (block.type == typeId) {
        return block;
      }
    }
    return addBlock(projectId, typeId);
  }

  Future<Block> updateBlockData(Block block, Map<String, Object?> data) async {
    final updatedBlock = block.withData(data, now());
    await store.saveBlock(updatedBlock, pending: true);
    return updatedBlock;
  }

  Future<void> removeBlock(Block block) async {
    await store.saveBlock(block.delete(now()), pending: true);
  }
}
