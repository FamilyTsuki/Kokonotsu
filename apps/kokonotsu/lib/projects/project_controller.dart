import 'package:flutter/foundation.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';

import '../storage/app_data.dart';

/// Blocs d'un projet, affichés sur l'écran du projet, lus dans la copie locale.
class ProjectController extends ChangeNotifier {
  ProjectController({required this.data, required this.project}) {
    data.syncer.addListener(_reloadAfterSync);
  }

  final AppData data;

  /// Projet affiché, remplacé quand on le modifie depuis cet écran.
  Project project;

  List<Block> blocks = [];

  /// Faux tant que la copie locale n'a pas encore été lue.
  bool hasLoaded = false;
  bool _disposed = false;

  /// Pourquoi la dernière synchronisation a échoué, ou `null`.
  String? get syncProblem {
    return data.syncer.problem;
  }

  /// Affiche la copie locale, puis la met à jour avec le serveur.
  Future<void> load() async {
    await _reload();
    await _syncThenReload();
  }

  Future<void> describeProject(String newDescription) async {
    project = await data.changes.describeProject(project, newDescription);
    if (_disposed) {
      return;
    }
    notifyListeners();
    await _syncThenReload();
  }

  Future<void> addBlock(String type) async {
    await data.changes.addBlock(project.id, type);
    await _reload();
    await _syncThenReload();
  }

  Future<void> removeBlock(Block block) async {
    await data.changes.removeBlock(block);
    await _reload();
    await _syncThenReload();
  }

  Future<void> updateBlockData(
    Block block,
    Map<String, Object?> newData,
  ) async {
    await data.changes.updateBlockData(block, newData);
    await _reload();
    await _syncThenReload();
  }

  @override
  void dispose() {
    _disposed = true;
    data.syncer.removeListener(_reloadAfterSync);
    super.dispose();
  }

  Future<void> _syncThenReload() async {
    await data.syncer.sync();
    await _reload();
  }

  void _reloadAfterSync() {
    _reload();
  }

  Future<void> _reload() async {
    final storedBlocks = await data.store.listBlocks(project.id);
    if (_disposed) {
      return;
    }
    blocks = storedBlocks;
    hasLoaded = true;
    notifyListeners();
  }
}
