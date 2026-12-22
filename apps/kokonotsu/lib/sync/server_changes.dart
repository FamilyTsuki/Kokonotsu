import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_sync/kokonotsu_sync.dart';

import '../storage/local_store.dart';

/// Enregistre les versions reçues du serveur dans la copie locale.
///
/// Un élément encore en attente sur l'appareil n'est pas écrasé : il est
/// fusionné, et reste en attente pour le prochain envoi.
Future<void> applyServerChanges(LocalStore store, SyncResponse response) async {
  for (final project in response.projects) {
    await _applyProject(store, project);
  }
  for (final block in response.blocks) {
    await _applyBlock(store, block);
  }
  for (final note in response.notes) {
    await _applyNote(store, note);
  }
}

Future<void> _applyNote(LocalStore store, Note fromServer) async {
  final local = await store.findNote(fromServer.id);
  if (local == null || !await store.isNotePending(fromServer.id)) {
    await store.saveNote(fromServer, pending: false);
    return;
  }
  final merge = mergeNote(fromServer, local);
  await store.saveNote(merge.value, pending: true);
}

Future<void> _applyProject(LocalStore store, Project fromServer) async {
  final local = await store.findProject(fromServer.id);
  final pending = await store.isProjectPending(fromServer.id);
  if (local == null || !pending) {
    await store.saveProject(fromServer, pending: false);
    return;
  }
  final merge = mergeProject(fromServer, local);
  await store.saveProject(merge.value, pending: true);
}

Future<void> _applyBlock(LocalStore store, Block fromServer) async {
  final local = await store.findBlock(fromServer.id);
  final pending = await store.isBlockPending(fromServer.id);
  if (local == null || !pending) {
    await store.saveBlock(fromServer, pending: false);
    return;
  }
  final merge = mergeBlock(fromServer, local);
  await store.saveBlock(merge.value, pending: true);
}
