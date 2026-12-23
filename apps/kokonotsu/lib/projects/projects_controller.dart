import 'package:flutter/foundation.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_journal_block/kokonotsu_journal_block.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

import '../blocks/journal/journal_entry_draft.dart';
import '../storage/app_data.dart';
import '../widget/widget_publisher.dart';
import '../widget/widget_summary.dart';
import 'loaded_project.dart';
import 'project_overview.dart';
import 'task_tally.dart';

/// Liste des projets affichée sur l'écran principal, lue dans la copie locale.
class ProjectsController extends ChangeNotifier {
  ProjectsController({required this.data, required this.widgetPublisher}) {
    data.syncer.addListener(_reloadAfterSync);
  }

  final AppData data;
  final WidgetPublisher widgetPublisher;

  List<ProjectOverview> projects = [];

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
    await data.syncer.sync();
    await _reload();
  }

  Future<void> createProject(String name) async {
    await data.changes.createProject(name);
    await load();
  }

  Future<void> renameProject(Project project, String newName) async {
    await data.changes.renameProject(project, newName);
    await load();
  }

  Future<void> describeProject(Project project, String newDescription) async {
    await data.changes.describeProject(project, newDescription);
    await load();
  }

  Future<void> deleteProject(Project project) async {
    await data.changes.deleteProject(project);
    await load();
  }

  /// Ajoute une tâche au premier bloc tâches du projet, créé s'il manque.
  Future<void> addTask(String projectId, String title) async {
    final block = await data.changes.findOrAddBlock(
      projectId,
      const TasksBlockType().id,
    );
    final updatedTasks = TaskList.fromData(block.data).withNewTask(title);
    await data.changes.updateBlockData(block, updatedTasks.toData());
    await load();
  }

  /// Écrit une note dans le premier bloc journal du projet, créé s'il manque.
  Future<void> writeJournalEntry(
    String projectId,
    JournalEntryDraft draft,
  ) async {
    final block = await data.changes.findOrAddBlock(
      projectId,
      const JournalBlockType().id,
    );
    final updatedJournal = Journal.fromData(block.data).withNewEntry(
      title: draft.title,
      text: draft.text,
      writtenAt: data.changes.now(),
    );
    await data.changes.updateBlockData(block, updatedJournal.toData());
    await load();
  }

  @override
  void dispose() {
    _disposed = true;
    data.syncer.removeListener(_reloadAfterSync);
    super.dispose();
  }

  void _reloadAfterSync() {
    _reload();
  }

  Future<void> _reload() async {
    final loadedProjects = await loadLocalProjects(data.store);
    if (_disposed) {
      return;
    }
    projects = _buildOverviews(loadedProjects);
    hasLoaded = true;
    notifyListeners();
    await widgetPublisher.publish(
      summarizeProjects(loadedProjects, data.registry),
    );
  }

  List<ProjectOverview> _buildOverviews(List<LoadedProject> loadedProjects) {
    final overviews = <ProjectOverview>[];
    for (final loaded in loadedProjects) {
      final progress = computeProjectProgress(loaded.blocks, data.registry);
      overviews.add(
        ProjectOverview(
          project: loaded.project,
          progress: progress,
          tasks: TaskTally.fromBlocks(loaded.blocks),
        ),
      );
    }
    return overviews;
  }
}
