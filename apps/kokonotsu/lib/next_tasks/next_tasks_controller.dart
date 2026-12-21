import 'package:flutter/foundation.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

import '../projects/loaded_project.dart';
import '../storage/app_data.dart';

/// Tâches à faire de tous les projets, les plus urgentes d'abord, lues dans
/// la copie locale.
class NextTasksController extends ChangeNotifier {
  NextTasksController({required this.data}) {
    data.syncer.addListener(_reloadAfterSync);
  }

  final AppData data;

  List<OpenTask> openTasks = [];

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

  /// Coche ou décoche la tâche dans son bloc.
  Future<void> setDone(OpenTask openTask, {required bool done}) async {
    final block = await data.store.findBlock(openTask.block.id);
    if (block == null) {
      return;
    }
    final updatedTasks = TaskList.fromData(block.data)
        .withTaskDone(openTask.task.id, done: done);
    await data.changes.updateBlockData(block, updatedTasks.toData());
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
    final loadedProjects = await loadLocalProjects(data.store);
    if (_disposed) {
      return;
    }
    openTasks = sortByUrgency(_collectOpenTasks(loadedProjects));
    hasLoaded = true;
    notifyListeners();
  }

  List<OpenTask> _collectOpenTasks(List<LoadedProject> loadedProjects) {
    final collected = <OpenTask>[];
    for (final loaded in loadedProjects) {
      collected.addAll(openTasksOf(loaded.project, loaded.blocks));
    }
    return collected;
  }
}
